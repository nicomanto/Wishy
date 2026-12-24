package templates

import (
	"embed"
	"html/template"
	"net/url"
	"strings"
	"sync"
)

type HtmlTemplateType string

const (
	WishListHtmlTemplateType   HtmlTemplateType = "wishlist"
	ErrorPageHtmlTemplateType  HtmlTemplateType = "errorpage"
	ManagementHtmlTemplateType HtmlTemplateType = "management"
)

//go:embed html/*
var files embed.FS

var once sync.Once
var HtmlTpls map[HtmlTemplateType]*template.Template

func InitHtmlTpls() map[HtmlTemplateType]*template.Template {
	once.Do(func() {
		funcs := template.FuncMap{"host": linkHost, "icon": categoryIcon}
		HtmlTpls = make(map[HtmlTemplateType]*template.Template)
		for kind, name := range map[HtmlTemplateType]string{
			WishListHtmlTemplateType:   "wishList.tpl",
			ErrorPageHtmlTemplateType:  "errorPage.tpl",
			ManagementHtmlTemplateType: "management.tpl",
		} {
			HtmlTpls[kind] = template.Must(template.New(name).Funcs(funcs).ParseFS(files, "html/"+name, "html/shared.tpl", "html/style.css"))
		}
	})
	return HtmlTpls
}

func linkHost(link string) string {
	u, err := url.Parse(link)
	if err != nil || (u.Scheme != "https" && u.Scheme != "http") {
		return ""
	}
	return strings.TrimPrefix(u.Hostname(), "www.")
}

func categoryIcon(name string) string {
	switch strings.ToLower(strings.TrimSpace(name)) {
	case "audio", "music", "musica":
		return "audio"
	case "books", "libri", "lettura":
		return "book"
	case "coffee", "caffè", "cucina", "kitchen":
		return "coffee"
	case "photography", "foto", "fotografia":
		return "camera"
	case "tech", "technology", "tecnologia", "tecnologie", "elettronica", "electronics",
		"informatica", "hardware", "pc", "computer", "gadget", "accessori tech", "tech accessories":
		return "tech"
	case "nerd", "geek", "gaming", "games", "videogames", "video games", "videogiochi", "giochi",
		"console", "retrogaming", "retro gaming", "nintendo", "playstation", "xbox",
		"nerd stuff", "cose da nerd", "roba da nerd", "gadget nerd", "manga", "anime", "fumetti", "comics":
		return "alien"
	default:
		return "folder"
	}
}
