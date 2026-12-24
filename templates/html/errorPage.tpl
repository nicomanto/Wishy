<!DOCTYPE html>
<html lang="en">
<head>
    {{template "head"}}
    <title>{{.ErrorCode}} · {{.ErrorMessage}} · Wishy</title>
</head>
<body>
<main class="center">
    {{template "brand"}}
    <section class="panel">
        <p class="code">{{.ErrorCode}}</p>
        <h1>{{.ErrorMessage}}</h1>
        <p>{{.FriendlyErrorMessage}}</p>
        {{if eq .ErrorCode "500"}}
        <button class="primary" onclick="location.reload()">Try again</button>
        {{else}}
        <p>Check that you have the full wishlist link.</p>
        {{end}}
    </section>
</main>
</body>
</html>
