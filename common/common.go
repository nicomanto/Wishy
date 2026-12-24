package common

import (
	"encoding/json"
	"mime"

	"github.com/aws/aws-lambda-go/events"
)

func JSONResponse(m interface{}) (*events.APIGatewayProxyResponse, error) {
	j, err := json.Marshal(m)
	if err != nil {
		return nil, err
	}
	return &events.APIGatewayProxyResponse{
		StatusCode: 200,
		Headers:    map[string]string{"Content-Type": "application/json"},
		Body:       string(j),
	}, nil
}

func HTMLResponse(body string) (*events.APIGatewayProxyResponse, error) {
	return &events.APIGatewayProxyResponse{
		StatusCode: 200,
		Headers:    map[string]string{"Content-Type": "text/html; charset=utf-8"},
		Body:       body,
	}, nil
}

func PDFResponse(body, filename string, forceDownload bool) (*events.APIGatewayProxyResponse, error) {
	disposition := "inline"
	if forceDownload {
		disposition = "attachment"
	}
	return &events.APIGatewayProxyResponse{
		StatusCode: 200,
		Headers: map[string]string{
			"Content-Type":        "application/pdf",
			"Content-Disposition": mime.FormatMediaType(disposition, map[string]string{"filename": filename}),
		},
		Body:            body,
		IsBase64Encoded: true,
	}, nil
}
