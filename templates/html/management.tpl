<!DOCTYPE html>
<html lang="en">
<head>
    {{template "head"}}
    <title>Wish Management · Wishy</title>
</head>
<body>
{{if not .Authenticated}}
<main class="center">
    {{template "brand"}}
    <section class="panel">
        <h1>Sign in to Wishy</h1>
        {{if .Error}}<div class="error" role="alert">{{.Error}}</div>{{end}}
        <form method="post" action="{{.Path}}">
            <input type="hidden" name="action" value="login">
            <label>Username<input name="username" autocomplete="username" required></label>
            <label>Password<input name="password" type="password" autocomplete="current-password" required></label>
            <button type="submit" class="primary">Sign in</button>
        </form>
    </section>
</main>
{{else}}
<header>
    {{template "brand"}}
    <nav>
        <a class="button" href="wishes?uid={{.User.ID.Hex}}" target="_blank" rel="noopener">{{template "icon" "eye"}}View list</a>
        <form method="post" action="{{.Path}}">
            <button class="quiet" name="action" value="logout">Sign out</button>
        </form>
    </nav>
</header>
<main>
    {{if .Error}}<p class="error" role="alert">{{.Error}}</p>{{end}}
    <noscript><p class="error">Enable JavaScript to edit your wishlist.</p></noscript>
    <div class="management">
        <div>
            <h1>My wishlist</h1>
            <p>{{.User.Username}} · {{.PublicCount}} public · {{len .Wishes}} total</p>
        </div>
        {{if .Categories}}
        <button class="primary" data-editor="wish">{{template "icon" "plus"}}Add wish</button>
        {{end}}
        <button class="primary" data-editor="category" {{if .Categories}}hidden{{end}}>{{template "icon" "plus"}}Add category</button>
    </div>

    {{$groups := .Groups}}
    <div class="toolbar">
        <div class="filters" role="group" aria-label="Filter by category">
            <button data-filter="all" aria-pressed="true">{{template "icon" "grid"}}All wishes</button>
            <button data-filter="categories" aria-pressed="false">{{template "icon" "folder"}}Categories</button>
            {{range $groups}}
            {{if .Wishes}}<button data-filter="{{.ID.Hex}}" aria-pressed="false">{{template "icon" (icon .Name)}}{{.Name}}</button>{{end}}
            {{end}}
        </div>
        {{template "sort"}}
    </div>

    {{range $group := $groups}}
    {{if .Wishes}}
    <section data-group="{{.ID.Hex}}">
        <h2><span>{{.Name}}</span><small>{{len .Wishes}}</small></h2>
        <ul class="list wishes">
            {{range .Wishes}}
            <li class="row" data-name="{{.Name}}" data-priority="{{printf "%d" .Preference}}" data-recent="{{.Ts.Unix}}">
                <div class="tile">{{template "icon" (icon $group.Name)}}</div>
                <div class="name">
                    {{.Name}}{{if not .Active}}<span class="tag hidden">Hidden</span>{{end}}
                    {{with host .Link}}<small>{{.}}</small>{{end}}
                </div>
                {{template "stars" .Preference}}
                <button class="edit" aria-label="Edit {{.Name}}" data-editor="wish" data-id="{{.ID.Hex}}"
                    data-link="{{.Link}}" data-active="{{.Active}}" data-category="{{.Category.ID.Hex}}">
                    {{template "icon" "manage"}}
                </button>
            </li>
            {{end}}
        </ul>
    </section>
    {{end}}
    {{end}}
    {{if not .Wishes}}
    <p class="empty" data-group="empty">{{if .Categories}}Add your first wish.{{else}}Create a category to start your wishlist.{{end}}</p>
    {{end}}

    <section data-group="categories" hidden>
        <h2>Categories <small>{{len .Categories}}</small></h2>
        {{if .Categories}}
        <ul class="list">
            {{range $i, $category := .Categories}}
            {{$count := len (index $groups $i).Wishes}}
            <li class="row" data-name="{{.Name}}">
                <div class="tile">{{template "icon" (icon .Name)}}</div>
                <div class="name">{{.Name}}<small>{{$count}} {{if eq $count 1}}wish{{else}}wishes{{end}}</small></div>
                <button class="edit" aria-label="Edit {{.Name}}" data-editor="category" data-id="{{.ID.Hex}}" data-count="{{$count}}">
                    {{template "icon" "manage"}}
                </button>
            </li>
            {{end}}
        </ul>
        {{else}}
        <p class="empty">Create a category to start your wishlist.</p>
        {{end}}
    </section>
</main>

<dialog id="editor" aria-labelledby="modal-title">
    <form method="post" action="{{.Path}}">
        <div class="toolbar">
            <h2 id="modal-title"></h2>
            <button class="edit" type="button" aria-label="Close" onclick="this.closest('dialog').close()">✕</button>
        </div>
        <input type="hidden" name="action">
        <input type="hidden" id="item-id">
        <label>Name<input name="name" required pattern=".*\S.*" autofocus></label>
        <label class="wish-only">Link (optional)
            <input name="link" type="url" pattern="[Hh][Tt][Tt][Pp][Ss]?://.+" maxlength="2048" placeholder="https://">
        </label>
        <div class="fields wish-only">
            <label>Category
                <select name="category_id" required>
                    {{range .Categories}}<option value="{{.ID.Hex}}">{{.Name}}</option>{{end}}
                </select>
            </label>
            <label>Priority
                <select name="preference">
                    <option value="1">Low</option>
                    <option value="2" selected>Medium</option>
                    <option value="3">High</option>
                </select>
            </label>
        </div>
        <label class="switch wish-only"><input type="checkbox" name="active" checked>Show on public wishlist</label>
        <p id="in-use" hidden>Move all wishes out of this category before deleting it.</p>
        <div class="actions">
            <button type="submit" class="primary save">Save changes</button>
            <button type="button" class="danger">Delete</button>
        </div>
    </form>
</dialog>
{{template "filters"}}
<script>
    const addWish = document.querySelector('.management [data-editor="wish"]');
    const addCategory = document.querySelector('.management [data-editor="category"]');
    for (const button of filters) {
        button.addEventListener('click', () => {
            const categories = button.dataset.filter === 'categories';
            if (addWish) addWish.hidden = categories;
            addCategory.hidden = addWish && !categories;
        });
    }

    const editor = document.getElementById('editor');
    const form = editor.querySelector('form');
    const fields = form.elements;
    const remove = editor.querySelector('.danger');
    for (const button of document.querySelectorAll('[data-editor]')) {
        button.addEventListener('click', () => {
            form.reset();
            const {editor: kind, id, count, link, active, category} = button.dataset;
            const wish = kind === 'wish';
            const row = button.closest('.row');
            const title = (id ? 'Edit ' : 'Add ') + kind;
            document.getElementById('modal-title').textContent = title;
            fields.action.value = kind + (id ? '_update' : '_create');
            const itemID = document.getElementById('item-id');
            itemID.name = kind + '_id';
            itemID.value = id || '';
            itemID.disabled = !id;
            fields.name.maxLength = wish ? 200 : 100;
            fields.name.value = row?.dataset.name || '';
            for (const area of form.querySelectorAll('.wish-only')) {
                area.hidden = !wish;
                for (const input of area.querySelectorAll('input,select')) input.disabled = !wish;
            }
            if (wish) {
                const selected = document.querySelector('[data-filter][aria-pressed=true]').dataset.filter;
                const categorySelect = form.querySelector('select[name="category_id"]');
                if (id || selected !== 'all') categorySelect.value = category || selected;
                fields.link.value = link || '';
                fields.preference.value = row?.dataset.priority || '2';
                fields.active.checked = !id || active === 'true';
            }
            document.getElementById('in-use').hidden = !(Number(count) > 0);
            remove.hidden = !id || Number(count) > 0;
            remove.onclick = () => {
                if (!confirm('Delete “' + row.dataset.name + '”?')) return;
                fields.action.value = kind + '_delete';
                form.submit();
            };
            editor.querySelector('.save').textContent = id ? 'Save changes' : title;
            editor.showModal();
        });
    }
</script>
{{end}}
</body>
</html>
