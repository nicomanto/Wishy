# Wishy
Portal to manage wish list

## Introduction
This project create different aws lambda endpoints in order to manage a wish list. For example create the main wish list page with wishes list grouped by categories

## Technology
- [Go](https://go.dev/)
- [AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/welcome.html)
- [AWS API Gateway](https://docs.aws.amazon.com/apigateway/latest/developerguide/welcome.html)
- [MongoDB](https://www.mongodb.com/docs/)
- [Serverless](https://www.serverless.com/framework/docs)

## Deploy
This project deploy over an AWS account (specified by credential stored in github secret variables) by a github action supported by Serverless framework

## Request handling
`main.go` connects to MongoDB and routes each API Gateway request to the controller for its endpoint:

- `/manage` is handled by `controllers.HandleManagement`. The controller dispatches `GET` and `POST` requests, handles sign-in and sign-out, renders the management page, and routes form actions.
- `/wishes` and `/wishes/pdf` are handled by the wishlist page controllers in `controllers/wishes.go`.

Management form actions are dispatched internally to category and wish operations in `controllers/management.go`. Each operation validates its form values and scopes database changes to the signed-in user's ID. The HTML page is defined in `templates/html/management.tpl`.

## Wish management
The `/manage` page lets a user sign in and manage their categories and wishes. The `users` collection must contain an `uname` and a generated `pw` for each account, in addition to the existing `_id` and `name` fields. The login form still labels these fields “Username” and “Password”. For example:

```json
{
  "_id": { "$oid": "..." },
  "name": "Display name",
  "uname": "manager",
  "pw": "<bcrypt hash>"
}
```

The `pw` field must contain a bcrypt hash; plaintext passwords are not accepted. Generate a hash for each manually created account with Go:

```go
hash, err := bcrypt.GenerateFromPassword([]byte("your-generated-password"), bcrypt.DefaultCost)
if err != nil {
    panic(err)
}
fmt.Println(string(hash))
```

Import `golang.org/x/crypto/bcrypt` and `fmt` when running this snippet, then store the printed hash in `pw`. Bcrypt accepts passwords up to 72 bytes. The application does not create or reset accounts. Use generated passwords and serve the management page over HTTPS. The login cookie is HTTP-only, expires after 12 hours, and is signed using that user's stored password hash. A successful login updates `last_login`. Creating, updating, or deleting a wish updates `last_wish_update`. Categories and wishes are scoped to the signed-in user's ID. A category cannot be deleted while wishes are still assigned to it.

## Public wishlist and PDF

Both `GET /wishes?uid=<user-id>` and `GET /wishes/pdf?uid=<user-id>` use the existing user ID and include only active wishes. Category filters and sorting run in the browser. The PDF contains the full public list. No additional query parameters or database fields are required.

The management page uses JavaScript to open its editors and submits the existing POST forms. The New badge uses the stored wish timestamp (`ts`). Editing a wish or renaming its category now preserves that timestamp. Existing timestamps are left unchanged.

## Tests

Run `go test ./...` and `go vet ./...`. To also exercise user isolation, category grouping and PDF responses, point `WISHY_TEST_MONGODB_URI` at a test MongoDB instance and run `go test ./controllers -count=1`. The integration test creates a uniquely named temporary database and drops it when done.
