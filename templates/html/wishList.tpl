{{define "gift"}}
<svg class="art" viewBox="0 0 450 210" aria-hidden="true">
<defs>
<linearGradient id="box" x2=".8" y2="1"><stop stop-color="#daf4ff"/><stop offset="1" stop-color="#65b5ff"/></linearGradient>
<linearGradient id="side" x2=".6" y2="1"><stop stop-color="#1455b4"/><stop offset="1" stop-color="#398bed"/></linearGradient>
<linearGradient id="gold" x2=".75" y2="1"><stop stop-color="#ffedac"/><stop offset=".55" stop-color="#ffca68"/><stop offset="1" stop-color="#fca247"/></linearGradient>
<linearGradient id="shine" x2=".25" y2="1"><stop stop-color="#fff5c3"/><stop offset="1" stop-color="#ffb448"/></linearGradient>
<path id="glint" d="M0 -13Q2 -2 10 0Q2 2 0 13Q-2 2 -10 0Q-2 -2 0 -13"/>
</defs>
<g fill="none" stroke="#73c0ff" stroke-width=".8" opacity=".27">
<ellipse cx="245" cy="111" rx="202" ry="65" transform="rotate(-16 245 111)"/>
<ellipse cx="256" cy="116" rx="185" ry="120" transform="rotate(-23 256 116)"/>
<ellipse cx="245" cy="111" rx="148" ry="106" transform="rotate(29 245 111)"/>
</g>
<g fill="#ffd974"><use href="#glint" transform="translate(118 74) scale(1.05)"/><use href="#glint" transform="translate(361 116) scale(1.3)"/><use href="#glint" transform="translate(308 23) scale(.5)"/><circle cx="153" cy="153" r="3"/><circle cx="403" cy="66" r="2.4"/></g>
<g fill="#d8f4ff"><use href="#glint" transform="translate(154 38) scale(.53)"/><use href="#glint" transform="translate(343 62) scale(.82)"/><use href="#glint" transform="translate(93 157) scale(.65)"/><circle cx="45" cy="89" r="2"/><circle cx="320" cy="169" r="3"/><circle cx="136" cy="103" r="1.8"/></g>
<path d="M134 134q7-15 17-11M336 144q-4 12 7 15M191 40l-5-9M377 79l-9 5" fill="none" stroke="#83cdff" stroke-width="5" stroke-linecap="round"/>
<g transform="translate(241 106) rotate(10)">
<path d="M-65 -8V57Q-65 62 -60 63L13 79L13 7Z" fill="url(#box)"/>
<path d="M13 79L61 53Q65 51 65 47V-14L13 7Z" fill="url(#side)"/>
<path d="M-65 -7L13 9L65 -17V-4L13 23L-65 7Z" fill="#0e357c" opacity=".32"/>
<path d="M-37 0L-15 4V73L-37 68Z" fill="url(#gold)"/>
<path d="M32 3L47 -4V61L32 69Z" fill="#f3a342"/>
<path d="M-72 -31L-18 -52L71 -37L14 -13Z" fill="#e5f7ff"/>
<path d="M-72 -31L14 -13V13L-70 -4Q-72 -4 -72 -7Z" fill="#93cfff"/>
<path d="M14 -13L71 -37V-17Q71 -14 68 -13L14 13Z" fill="#4494f1"/>
<path d="M-42 -37L37 -23L54 -30L-25 -45Z" fill="#ffc360"/>
<path d="M35 -22L51 -29V-5L35 2Z" fill="#f6a634"/>
<path d="M-42 -25L15 -46L39 -42L-17 -20Z" fill="#ffe59e"/>
<path d="M-42 -25L-17 -20V7L-42 2Z" fill="url(#shine)"/>
<path d="M-1 -37C-24 -84 -61 -68 -46 -45C-38 -37 -15 -33 -1 -37Z" fill="#e78b34"/>
<path d="M-2 -36C-23 -91 -68 -71 -47 -46C-53 -62 -30 -67 -15 -38Z" fill="url(#shine)"/>
<path d="M0 -37C3 -74 40 -90 46 -66Q53 -39 0 -37" fill="#ed9439"/>
<path d="M0 -37C3 -74 40 -90 46 -66C36 -79 20 -56 14 -40Z" fill="url(#shine)"/>
<path d="M2 -37Q27 -47 51 -37L42 -32L44 -26Q23 -36 2 -33M-3 -38Q-32 -47 -52 -32L-44 -30L-45 -25Q-24 -35 -3 -32" fill="url(#gold)"/>
<rect x="-10" y="-49" width="22" height="17" rx="7" fill="url(#shine)"/>
</g></svg>
{{end}}
<!DOCTYPE html>
<html lang="en">
<head>
    {{template "head"}}
    <title>{{.Username}}’s wishlist · Wishy</title>
</head>
<body>
<header>
    {{template "brand"}}
    <nav>
        <button id="download" class="primary">{{template "icon" "download"}}<span><span class="extra">Download </span>PDF</span></button>
    </nav>
</header>
<main>
    <p id="download-error" class="error" role="alert" hidden>Couldn’t download the PDF. Please try again.</p>
    <div class="hero">
        <div>
            <h1>{{.Username}}’s <span>wishlist</span></h1>
            <p class="meta">
                {{$count := .Count}}<span>{{$count}} {{if eq $count 1}}wish{{else}}wishes{{end}}</span>
                {{with .LastUpdate}}<i></i><span>Updated {{.}}</span>{{end}}
            </p>
        </div>
        {{template "gift"}}
    </div>

    {{if .Wishes}}
    <div class="toolbar">
        <div class="filters" role="group" aria-label="Filter by category">
            <button data-filter="all" aria-pressed="true">{{template "icon" "grid"}}All wishes</button>
            {{range $i, $category := .Wishes}}
            <button data-filter="{{$i}}" aria-pressed="false">{{template "icon" (icon .Cat)}}{{.Cat}}</button>
            {{end}}
        </div>
        {{template "sort"}}
    </div>
    {{end}}

    {{range $i, $category := .Wishes}}
    <section data-group="{{$i}}">
        <h2><span>{{.Cat}}</span><small>{{len .Wishes}}</small></h2>
        <ul class="list wishes">
            {{range .Wishes}}
            {{$host := host .Link}}
            <li class="row" data-name="{{.Name}}" data-priority="{{printf "%d" .Preference}}" data-recent="{{.Ts.Unix}}">
                <div class="tile">{{template "icon" (icon $category.Cat)}}</div>
                <div class="name">
                    {{if $host}}<a href="{{.Link}}" target="_blank" rel="noopener noreferrer">{{.Name}}</a>{{else}}{{.Name}}{{end}}{{if .IsRecent}}<span class="tag">New</span>{{end}}
                    {{if $host}}<small>{{$host}}</small>{{end}}
                </div>
                {{template "stars" .Preference}}
                <span class="open">{{if $host}}{{template "icon" "out"}}{{end}}</span>
            </li>
            {{end}}
        </ul>
    </section>
    {{else}}
    <p class="empty">No wishes yet.</p>
    {{end}}
</main>
{{if .Wishes}}{{template "filters"}}{{end}}
<script>
    const download = document.getElementById('download');
    download.addEventListener('click', async () => {
        const error = document.getElementById('download-error');
        error.hidden = true;
        download.disabled = true;
        try {
            const url = new URL(location.href);
            url.pathname = url.pathname.replace(/\/$/, '') + '/pdf';
            url.search = new URLSearchParams({uid: url.searchParams.get('uid')});
            const response = await fetch(url, {headers: {Accept: 'application/pdf'}});
            const type = response.headers.get('Content-Type') || '';
            if (!response.ok || type.split(';')[0].trim().toLowerCase() !== 'application/pdf') {
                throw new Error('Invalid PDF response');
            }
            const link = document.createElement('a');
            link.href = URL.createObjectURL(await response.blob());
            link.download = 'wishlist.pdf';
            document.body.append(link);
            link.click();
            link.remove();
            setTimeout(() => URL.revokeObjectURL(link.href), 1000);
        } catch {
            error.hidden = false;
        } finally {
            download.disabled = false;
        }
    });
</script>
</body>
</html>
