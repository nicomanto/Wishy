{{define "head"}}
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>{{template "style.css"}}</style>
{{end}}

{{define "brand"}}
<div class="brand"><svg aria-hidden="true" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M5 16v10q0 2 2 2h18q2 0 2-2V16M16 11v17"/><rect x="3" y="10" width="26" height="6" rx="2"/><path d="M16 10C14 -2 1 4 8 9Q10 10 16 10C18 -2 31 4 24 9Q22 10 16 10"/></svg>Wishy</div>
<svg aria-hidden="true" style="position:absolute;width:0;height:0">
    <path id="icon-manage" d="M13 6l5 5M4 20l5-1L21 7a2 2 0 0 0 0-3l-1-1a2 2 0 0 0-3 0L5 15z"/>
    <path id="icon-download" d="M12 3v12m-5-5 5 5 5-5M4 15v4q0 2 2 2h12q2 0 2-2v-4"/>
    <path id="icon-grid" d="M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z"/>
    <path id="icon-audio" d="M3 15v-3a9 9 0 0 1 18 0v3M3 15a2 2 0 0 1 2-2h3v8H6a3 3 0 0 1-3-3zM21 15a2 2 0 0 0-2-2h-3v8h2a3 3 0 0 0 3-3z"/>
    <path id="icon-book" d="M12 6Q8 3 2 5v15q5-2 10 1 5-3 10-1V5q-6-2-10 1v15"/>
    <path id="icon-coffee" d="M3 8h14v5a7 7 0 0 1-14 0zM17 9h2a3 3 0 0 1 0 6h-2M6 3v2m4-2v2m4-2v2"/>
    <path id="icon-camera" d="M3 6h4l2-3h6l2 3h4q1 0 1 2v10q0 2-2 2H4q-2 0-2-2V8q0-2 1-2M16 13a4 4 0 1 0-8 0 4 4 0 0 0 8 0"/>
    <path id="icon-tech" d="M7 5h10a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2ZM9 9h6v6H9zM8 2v3m4-3v3m4-3v3M8 19v3m4-3v3m4-3v3M2 8h3m-3 4h3m-3 4h3M19 8h3m-3 4h3m-3 4h3"/>
    <path id="icon-alien" fill="currentColor" stroke="none" fill-rule="evenodd"
          d="M6 3h2v2H6zM16 3h2v2h-2zM8 5h2v2H8zM14 5h2v2h-2zM6 7h12v2h2v2h2v6h-2v-2h-2v4h2v2h-4v-4H8v4H4v-2h2v-4H4v2H2v-6h2V9h2zM6 11h4v2H6zM14 11h4v2h-4z"/>
    <path id="icon-star" d="m12 2 3.1 6.4 7 1-5.1 5 1.2 7-6.2-3.3-6.2 3.3 1.2-7-5.1-5 7-1z"/>
    <path id="icon-out" d="M5 19 19 5M6 5h13v13"/>
    <path id="icon-sort" d="M8 20V4m-4 4 4-4 4 4m4-4v16m-4-4 4 4 4-4"/>
    <path id="icon-eye" d="M2 12q10-16 20 0-10 16-20 0M15 12a3 3 0 1 0-6 0 3 3 0 0 0 6 0"/>
    <path id="icon-plus" d="M12 4v16M4 12h16"/>
    <path id="icon-folder" d="M2 5q0-2 2-2h5l3 3h8q2 0 2 2v10q0 2-2 2H4q-2 0-2-2z"/>
</svg>
{{end}}

{{define "icon"}}<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><use href="#icon-{{.}}"/></svg>{{end}}

{{define "stars"}}
<span class="stars" role="img" aria-label="{{.}} priority" title="{{.}} priority">
    {{template "icon" "star"}}
    <span {{if lt . 2}}class="off"{{end}}>{{template "icon" "star"}}</span>
    <span {{if lt . 3}}class="off"{{end}}>{{template "icon" "star"}}</span>
</span>
{{end}}

{{define "sort"}}
<label class="sort">
    <span class="label">{{template "icon" "sort"}}<span>Priority</span></span>
    <select id="sort" aria-label="Sort wishes within each category">
        <option value="priority">Priority</option>
        <option value="name">Name</option>
        <option value="recent">Recent first</option>
    </select>
</label>
{{end}}

{{define "filters"}}
<script>
    const filters = document.querySelectorAll('[data-filter]');
    const sort = document.getElementById('sort');
    for (const button of filters) {
        button.addEventListener('click', () => {
            const filter = button.dataset.filter;
            for (const option of filters) {
                option.setAttribute('aria-pressed', option === button);
            }
            button.scrollIntoView({block: 'nearest', inline: 'nearest'});
            for (const group of document.querySelectorAll('[data-group]')) {
                group.hidden = filter === 'all' ? group.dataset.group === 'categories' : group.dataset.group !== filter;
            }
            sort.parentElement.hidden = filter === 'categories';
        });
    }

    function sortWishes() {
        sort.previousElementSibling.querySelector('span').textContent = sort.selectedOptions[0].textContent;
        for (const list of document.querySelectorAll('.wishes')) {
            const rows = Array.from(list.children);
            rows.sort((a, b) => {
                const key = sort.value;
                if (key !== 'name' && a.dataset[key] !== b.dataset[key]) {
                    return Number(b.dataset[key]) - Number(a.dataset[key]);
                }
                return a.dataset.name.localeCompare(b.dataset.name);
            });
            list.append(...rows);
        }
    }
    sort.addEventListener('change', sortWishes);
    sortWishes();
</script>
{{end}}
