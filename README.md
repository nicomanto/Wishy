# Wishy

Wishy is a multi-user wishlist app written in Go. Each user can organize wishes by category, set priorities, and choose which wishes appear on their public list. Visitors can filter the list in their browser or download the full public list as a PDF.

## Using Wishy

1. Sign in at `/manage` with an existing account.
2. Create a category, then add a wish. Clear **Show on public wishlist** to keep it hidden.
3. Select **View list** to open the public page. Anyone with the link can see the active wishes and download the PDF.

Use **Categories** in the management page to rename or delete a category. Move or delete all its wishes first, including hidden ones. The editors require JavaScript.

## HTTP routes

[API Gateway](serverless.yml) sends all requests to [one Lambda handler](main.go). Paths below are relative to the API base URL, including any stage prefix such as `/prod`.

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/manage` | Show the sign-in form or the signed-in user's management page. |
| POST | `/manage` | Sign in, sign out, or submit a category or wish form. |
| GET | `/wishes?uid=<user-id>` | Show active wishes grouped by category. |
| GET | `/wishes/pdf?uid=<user-id>` | Download all active wishes, regardless of browser filters. |

Both public routes take a single parameter, `uid`, the 24-character hexadecimal representation of the user's MongoDB ObjectId. A missing or malformed ID returns HTTP 400. An unknown user returns HTTP 404.

[Management actions](controllers/management.go) use the signed-in user's ID. [Public requests](controllers/wishes.go) filter by `uid` and `active: true`, then group wishes by `cat._id` so categories with the same name stay separate.

## Configuration

Set these environment variables on the Lambda function. The current [Serverless configuration](serverless.yml) and [deployment workflow](.github/workflows/ci.yml) leave them to the operator.

| Variable | Purpose |
| --- | --- |
| `MONGODB_URI` | Connection string for the MongoDB instance accessible from Lambda. |
| `DB_NAME` | Database containing the `users`, `categories`, and `wishes` collections. |

### Create an account

Provision accounts and reset passwords directly in MongoDB. Store a bcrypt hash in `pw`. The following Go snippet uses `golang.org/x/crypto/bcrypt` and `fmt`, with `password` supplied as a string of up to 72 bytes.

```go
hash, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
if err != nil {
    panic(err)
}
fmt.Println(string(hash))
```

Replace the placeholder below with the printed hash before running this example in `mongosh`. MongoDB generates the `_id` used for the public URLs.

```javascript
db.users.insertOne({
  name: "Alex",
  uname: "alex",
  pw: "<bcrypt hash>",
  is_recent_month_config: 1
})
```

- `name` appears on the public list and PDF. Use a distinct `uname` for each login.
- `is_recent_month_config` sets the **New** badge window in months. Editing a wish or renaming its category preserves the wish timestamp (`ts`).
- Wish changes update `last_wish_update`. Successful sign-ins update `last_login`.

Serve the management page over HTTPS. The session cookie is signed with the user's stored password hash, lasts 12 hours, and uses `HttpOnly`, `Secure`, and `SameSite=Strict`.

## Development

Use Go 1.24 or later. Run the standard checks from the repository root.

```sh
go test ./...
go vet ./...
```

To test user isolation, category grouping, and PDF responses against MongoDB, point `WISHY_TEST_MONGODB_URI` at a test instance. The integration test creates a temporary database and drops it when finished. It is skipped when the variable is unset.

```sh
WISHY_TEST_MONGODB_URI='mongodb://127.0.0.1:27017' go test ./controllers -run TestWishlistIsolation -count=1
```

The [HTML templates and CSS](templates/html) and [PDF fonts](models/wishes.go) are embedded in the Go binary. Rebuild after changing these resources.

## Deployment

[GitHub Actions](.github/workflows/ci.yml) runs the Go tests on every push. After a successful test run on `main`, it builds the Linux AMD64 Lambda executable and deploys the `prod` stage using the Serverless Framework.

The deployment job reads `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `SERVERLESS_ACCESS_KEY` from GitHub Actions secrets. The default AWS region is `eu-west-1`.
