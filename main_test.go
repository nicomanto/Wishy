package main

import (
	"bytes"
	"os"
	"strings"
	"testing"
	"time"
	"wishy/models"
	"wishy/templates"

	"github.com/stretchr/testify/require"
)

var mockWishesList models.UserWishes
var mockFriendlyError models.FriendlyError

func TestMain(m *testing.M) {
	setup()
	retCode := m.Run()
	os.Exit(retCode)
}

// tests setup
func setup() {
	// pre load html page
	templates.InitHtmlTpls()
	mockWishesList = models.UserWishes{
		Username: "username",
		Wishes: []models.WishByCategory{
			{
				Cat: "cat-1",
				Wishes: []models.BaseWish{
					{
						Name:       "wish-cat-1-name-1",
						Link:       "wish-cat-1-link-1",
						Preference: models.Low,
					},
					{
						Name:       "wish-cat-1-name-2",
						Link:       "wish-cat-1-link-2",
						Preference: models.Medium,
					},
					{
						Name:       "wish-cat-1-name-3",
						Link:       "wish-cat-1-link-3",
						Preference: models.High,
					},
				},
			},
			{
				Cat: "cat-2",
				Wishes: []models.BaseWish{
					{
						Name:       "wish-cat-2-name-1",
						Link:       "wish-cat-2-link-1",
						Preference: models.High,
					},
					{
						Name:       "wish-cat-2-name-2",
						Link:       "wish-cat-2-link-2",
						Preference: models.High,
					},
					{
						Name:       "wish-cat-2-name-3",
						Link:       "wish-cat-2-link-3",
						Preference: models.High,
					},
				}},
		},
	}
	mockFriendlyError = models.FriendlyErrorInit("400")
}

func TestRenderHtmlWishListPage(t *testing.T) {
	r := require.New(t)
	// load html page
	var responseBody strings.Builder
	err := templates.HtmlTpls[templates.WishListHtmlTemplateType].Execute(&responseBody, mockWishesList)
	r.NoError(err)
}

func TestRenderHtmlErrorPage(t *testing.T) {
	r := require.New(t)
	// load html page
	var responseBody strings.Builder
	err := templates.HtmlTpls[templates.ErrorPageHtmlTemplateType].Execute(&responseBody, mockFriendlyError)
	r.NoError(err)
}

func TestGenerateWishlistPDF(t *testing.T) {
	r := require.New(t)
	b, err := mockWishesList.GenerateWishlistPDF()
	r.NoError(err)
	r.NotNil(b)
}

func TestSetRecent(t *testing.T) {
	r := require.New(t)
	wish := models.BaseWish{
		Ts: time.Now().AddDate(0, -2, 0),
	}
	r.False(wish.IsRecent)
	wish.SetRecent(3)
	r.True(wish.IsRecent)
	wish.Ts = time.Now().AddDate(0, -4, 0)
	wish.SetRecent(3)
	r.False(wish.IsRecent)
}

func TestWishlistPDFPaginatesLongNames(t *testing.T) {
	category := models.WishByCategory{Cat: strings.Repeat("è", 100)}
	for i := 0; i < 12; i++ {
		category.Wishes = append(category.Wishes, models.BaseWish{
			Name:       strings.Repeat("M", 200),
			Link:       "https://example.org/item",
			Preference: models.High,
		})
	}
	list := models.UserWishes{Username: "Nicolò", Wishes: []models.WishByCategory{category}}
	pdf, err := list.GenerateWishlistPDF()
	require.NoError(t, err)
	require.Greater(t, bytes.Count(pdf, []byte("/Type /Page\n")), 1)
	require.Equal(t, len(category.Wishes), bytes.Count(pdf, []byte("https://example.org/item")))
}
