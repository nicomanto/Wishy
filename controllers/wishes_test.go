package controllers

import (
	"context"
	"encoding/base64"
	"errors"
	"net/http"
	"net/url"
	"os"
	"strings"
	"testing"
	"time"
	"wishy/models"
	"wishy/templates"

	"github.com/aws/aws-lambda-go/events"
	"github.com/stretchr/testify/require"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

func TestWishErrorResponses(t *testing.T) {
	for _, uid := range []string{"", "invalid"} {
		req := events.APIGatewayProxyRequest{QueryStringParameters: map[string]string{"uid": uid}}
		html, err := GetWishesPage(t.Context(), req, nil)
		require.NoError(t, err)
		require.Equal(t, http.StatusBadRequest, html.StatusCode)
		pdf, err := GetWishesPDFPage(t.Context(), req, nil)
		require.NoError(t, err)
		require.Equal(t, http.StatusBadRequest, pdf.StatusCode)
		require.Contains(t, pdf.Headers["Content-Type"], "text/html")
		require.False(t, pdf.IsBase64Encoded)
	}
	missing, err := renderWishError(errUserNotFound)
	require.NoError(t, err)
	require.Equal(t, http.StatusNotFound, missing.StatusCode)
	failed, err := renderWishError(errors.New("internal PDF details"))
	require.NoError(t, err)
	require.Equal(t, http.StatusInternalServerError, failed.StatusCode)
	require.NotContains(t, failed.Body, "internal PDF details")
}

func TestPublicWishLinks(t *testing.T) {
	page := models.UserWishes{Username: "Nico", Wishes: []models.WishByCategory{
		{Cat: "Books", Wishes: []models.BaseWish{
			{Name: "<b>paperback</b>", Preference: models.Low},
			{Name: "Web", Link: "https://www.example.org/item", Preference: models.High},
		}},
	}}
	var html strings.Builder
	err := templates.InitHtmlTpls()[templates.WishListHtmlTemplateType].Execute(&html, page)
	require.NoError(t, err)
	require.Contains(t, html.String(), "&lt;b&gt;paperback&lt;/b&gt;")
	require.Equal(t, 1, strings.Count(html.String(), "<a href="))
	require.Contains(t, html.String(), "<small>example.org</small>")
	require.Contains(t, html.String(), `aria-label="High priority"`)
}

// Run with WISHY_TEST_MONGODB_URI pointing to a test instance.
// This test creates and removes its own uniquely named database.
func TestWishlistIsolation(t *testing.T) {
	uri := os.Getenv("WISHY_TEST_MONGODB_URI")
	if uri == "" {
		t.Skip("set WISHY_TEST_MONGODB_URI for integration tests")
	}
	ctx, cancel := context.WithTimeout(t.Context(), 15*time.Second)
	defer cancel()
	client, err := mongo.Connect(ctx, options.Client().ApplyURI(uri))
	require.NoError(t, err)
	defer client.Disconnect(context.Background())
	db := client.Database("wishy_test_" + primitive.NewObjectID().Hex())
	defer db.Drop(context.Background())

	owner := models.User{ID: primitive.NewObjectID(), Name: "Owner", IsRecentMonthConfig: 1}
	other := models.User{ID: primitive.NewObjectID(), Name: "Other"}
	_, err = db.Collection("users").InsertMany(ctx, []any{owner, other})
	require.NoError(t, err)
	create := func(user models.User, name string, active bool) models.Wish {
		cat := models.Category{BaseCategory: models.BaseCategory{ID: primitive.NewObjectID(), Name: "Books"}, UserId: user.ID}
		_, err := db.Collection("categories").InsertOne(ctx, cat)
		require.NoError(t, err)
		wish := models.Wish{BaseWish: models.BaseWish{ID: primitive.NewObjectID(), Name: name, Link: "https://example.org/" + name, Preference: models.Medium, Ts: time.Now().AddDate(-1, 0, 0)}, Category: cat.BaseCategory, UserId: user.ID, Active: active}
		_, err = db.Collection("wishes").InsertOne(ctx, wish)
		require.NoError(t, err)
		return wish
	}
	first := create(owner, "first", true)
	create(owner, "second", true)
	create(owner, "hidden-item", false)
	foreign := create(other, "foreign-item", true)
	req := events.APIGatewayProxyRequest{QueryStringParameters: map[string]string{"uid": owner.ID.Hex()}}
	list, err := getUserWishes(ctx, req, db)
	require.NoError(t, err)
	require.Len(t, list.Wishes, 2)
	require.Equal(t, 2, list.Count())
	html, err := GetWishesPage(ctx, req, db)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, html.StatusCode)
	pdf, err := GetWishesPDFPage(ctx, req, db)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, pdf.StatusCode)
	require.True(t, pdf.IsBase64Encoded)
	data, err := base64.StdEncoding.DecodeString(pdf.Body)
	require.NoError(t, err)
	for _, body := range []string{html.Body, string(data)} {
		require.Contains(t, body, "https://example.org/first")
		require.Contains(t, body, "https://example.org/second")
		require.NotContains(t, body, "hidden-item")
		require.NotContains(t, body, "foreign-item")
	}
	form := url.Values{"name": {"Updated"}, "preference": {"2"}, "active": {"on"}, "category_id": {foreign.Category.ID.Hex()}}
	require.Error(t, createWish(ctx, form, owner, db))
	form.Set("category_id", first.Category.ID.Hex())
	form.Set("wish_id", foreign.ID.Hex())
	require.Error(t, updateWish(ctx, form, owner, db))
	require.Error(t, deleteWish(ctx, form, owner, db))
	form.Set("wish_id", first.ID.Hex())
	require.NoError(t, updateWish(ctx, form, owner, db))
	form.Set("name", "Renamed")
	require.NoError(t, updateCategory(ctx, form, owner, db))
	list, err = getUserWishes(ctx, req, db)
	require.NoError(t, err)
	require.Len(t, list.Wishes, 2)
	require.Equal(t, "Renamed", list.Wishes[1].Cat)
	require.False(t, list.Wishes[1].Wishes[0].IsRecent)
}
