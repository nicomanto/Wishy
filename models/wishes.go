package models

import (
	"time"

	"go.mongodb.org/mongo-driver/bson/primitive"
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
