package models

import (
	"bytes"
	"fmt"
	"time"

	"github.com/signintech/gopdf"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"golang.org/x/image/font/gofont/gobold"
	"golang.org/x/image/font/gofont/goregular"
)

type BaseWish struct {
	ID         primitive.ObjectID `json:"id" bson:"_id"`
	Name       string             `json:"name" bson:"name"`
	Link       string             `json:"link" bson:"link"`
	Preference PreferenceType     `json:"preference" bson:"preference"`
	IsRecent   bool               `json:"recent" bson:"recent"`
	Ts         time.Time          `json:"ts" bson:"ts"`
}

type Wish struct {
	BaseWish `json:",inline" bson:",inline"`
	Category BaseCategory       `json:"cat" bson:"cat"`
	UserId   primitive.ObjectID `json:"uid" bson:"uid"`
	Active   bool               `json:"active" bson:"active"`
}

func (w *BaseWish) SetRecent(month int) {
	monthsAgo := time.Now().AddDate(0, -month, 0)
	w.IsRecent = w.Ts.After(monthsAgo)
}

func (c BaseWish) DBCollectionName() string {
	return "wishes"
}

type PreferenceType int

const (
	Low PreferenceType = iota + 1
	Medium
	High
)

// Convert preference level to string
func (p PreferenceType) String() string {
	switch p {
	case Low:
		return "Low"
	case Medium:
		return "Medium"
	case High:
		return "High"
	default:
		return ""
	}
}

type WishByCategory struct {
	Cat    string     `json:"cat" bson:"cat"`
	Wishes []BaseWish `json:"wishes" bson:"wishes"`
}

type UserWishes struct {
	Wishes     []WishByCategory `json:"wishes" bson:"wishes"`
	Username   string           `json:"username" bson:"username"`
	LastUpdate string           `json:"last_update" bson:"last_update"`
}

func (user UserWishes) Count() int {
	count := 0
	for _, category := range user.Wishes {
		count += len(category.Wishes)
	}
	return count
}

// GenerateWishlistPDF keeps each wish with its priority and optional link.
func (user UserWishes) GenerateWishlistPDF() ([]byte, error) {
	var doc gopdf.GoPdf
	doc.Start(gopdf.Config{PageSize: *gopdf.PageSizeA4})
	if err := doc.AddTTFFontData("Regular", goregular.TTF); err != nil {
		return nil, err
	}
	if err := doc.AddTTFFontData("Bold", gobold.TTF); err != nil {
		return nil, err
	}

	const (
		left       = 40
		right      = 555
		bottom     = 800
		priorityX  = 428
		linkX      = 503
		lineHeight = 15
	)
	y := float64(0)
	text := func(x, y float64, value string) error {
		doc.SetXY(x, y)
		return doc.Text(value)
	}
	page := func() error {
		doc.AddPage()
		doc.SetStrokeColor(209, 224, 242)
		doc.SetTextColor(25, 94, 186)
		if err := doc.SetFont("Bold", "", 15); err != nil {
			return err
		}
		if err := text(left, 40, "Wishy"); err != nil {
			return err
		}
		if user.LastUpdate != "" {
			if err := doc.SetFont("Regular", "", 10); err != nil {
				return err
			}
			if err := text(451, 40, "Updated "+user.LastUpdate); err != nil {
				return err
			}
		}
		doc.Line(left, 53, right, 53)
		y = 82
		return nil
	}
	if err := page(); err != nil {
		return nil, err
	}
	if err := doc.SetFont("Bold", "", 22); err != nil {
		return nil, err
	}
	title, err := doc.SplitTextWithWordWrap(user.Username+"'s wishlist", right-left)
	if err != nil {
		return nil, err
	}
	doc.SetTextColor(17, 41, 75)
	for _, line := range title {
		if err := text(left, y, line); err != nil {
			return nil, err
		}
		y += 27
	}
	if user.Count() == 0 {
		if err := doc.SetFont("Regular", "", 12); err != nil {
			return nil, err
		}
		if err := text(left, y, "No wishes yet."); err != nil {
			return nil, err
		}
	}
	for _, category := range user.Wishes {
		if err := doc.SetFont("Bold", "", 14); err != nil {
			return nil, err
		}
		heading, err := doc.SplitTextWithWordWrap(category.Cat, right-left)
		if err != nil {
			return nil, err
		}
		for i, wish := range category.Wishes {
			if err := doc.SetFont("Regular", "", 11); err != nil {
				return nil, err
			}
			lines, err := doc.SplitTextWithWordWrap(wish.Name, priorityX-left-18)
			if err != nil {
				return nil, err
			}

			height := float64(len(lines)*lineHeight + 15)
			if i == 0 {
				height += float64(len(heading)*18 + 10)
			}
			newPage := y+height > bottom
			if newPage {
				if err := page(); err != nil {
					return nil, err
				}
			}
			if i == 0 || newPage {
				if err := doc.SetFont("Bold", "", 14); err != nil {
					return nil, err
				}
				doc.SetTextColor(25, 94, 186)
				for _, line := range heading {
					if err := text(left, y, line); err != nil {
						return nil, err
					}
					y += 18
				}
				y += 10
				if err := doc.SetFont("Regular", "", 11); err != nil {
					return nil, err
				}
			}
			doc.SetTextColor(65, 86, 114)
			if err := text(priorityX, y, wish.Preference.String()); err != nil {
				return nil, err
			}
			if wish.Link != "" {
				doc.SetTextColor(25, 94, 186)
				if err := text(linkX, y, "Open link"); err != nil {
					return nil, err
				}
				doc.AddExternalLink(wish.Link, linkX, y-11, right-linkX, 15)
			}
			doc.SetTextColor(17, 41, 75)
			for _, line := range lines {
				if err := text(left, y, line); err != nil {
					return nil, err
				}
				y += lineHeight
			}
			doc.Line(left, y-4, right, y-4)
			y += 15
		}
		y += 10
	}
	var buf bytes.Buffer
	if _, err := doc.WriteTo(&buf); err != nil {
		return nil, fmt.Errorf("write wishlist PDF: %w", err)
	}
	return buf.Bytes(), nil
}
