---
name: verify-app
description: Launch, drive and verify this Jekyll site (marsop.github.io) locally. Use to confirm a change works in the real site: serve it, fetch the home page and a post, check dark mode, projects and syntax highlighting.
---

# verify-app — Jekyll site

Run everything from the repo root. If Ruby was installed user-locally: `export PATH="$HOME/.local/ruby/bin:$PATH"`.

## Doctor
- `ruby -v && bundle -v` (Ruby 3.x). Missing → `bash .fredrin/setup.sh`.
- `bundle check` — gems in `vendor/bundle`. Missing → `bash .fredrin/setup.sh`.
- ImageMagick headers: `ls /usr/include/ImageMagick-*` (RMagick, used by `jekyll-responsive-image`).
- Without network/`PAGES_REPO_NWO`, `jekyll-github-metadata` may warn and the projects list may be empty; that is not a failure.

## Launch (clean state)
```
pkill -f "jekyll serve" || true
rm -rf _site .jekyll-cache
bundle exec jekyll serve --port 4000 --host 127.0.0.1 > /tmp/jekyll-serve.log 2>&1 &
```
Ready means usable, not "process started": poll until
`curl -sf http://127.0.0.1:4000/ | grep -q '<html'` succeeds (up to ~90s), and `/tmp/jekyll-serve.log` has no `Error`/`Liquid Exception`.

## Drive
Use `curl` (no browser needed); `BASE=http://127.0.0.1:4000`.
- Home: `curl -s $BASE/` — expect 200, `<html`, post cards (`theme-card`), masthead.
- Post page: pick a URL from `_site/` (posts live under `_posts/`, layout `_layouts/post.html`), e.g. `curl -s $BASE/2025/03/01/johnny-decimal/`; expect 200, `<h1 class="f00-light`, `Published <time`.
- Dark mode: `curl -s $BASE/ | grep -c "data-theme"` > 0; theme script in `_includes/header.html` sets `data-theme="dark"` from `localStorage.theme` / `prefers-color-scheme`; styles in `assets/styles.scss` (`[data-theme="dark"]`, `theme-*` classes).
- Projects list: `_includes/projects.html` / `repo-card.html`; options under `projects:` in `_config.yml`. Check the home HTML contains the projects section (cards may be empty offline).
- Syntax highlighting: a post with fenced code (e.g. `/2022/05/27/csharp-records/`) should contain `class="highlight"` / `language-`; Rouge styles in `_sass/_highlight-syntax.scss` (Fira Code, Dracula).

## Evidence
Save to `/tmp/verify-app/`: status codes (`curl -s -o /dev/null -w '%{http_code}'`), matched grep lines, and the tail of `/tmp/jekyll-serve.log`. Also `bundle exec jekyll build` and `bundle exec rake test` exit codes.

## Cleanup
`pkill -f "jekyll serve"`; remove `_site/`, `.jekyll-cache/` (git-ignored); never commit `vendor/bundle` or `Gemfile.lock`.

## Feature map
| Feature | Where | Check |
|---|---|---|
| Post list | `_layouts/home.html`, `_includes/post-card.html` | home lists `<article class="... theme-card">` |
| Post page | `_layouts/post.html`, `_posts/` | post URL 200, title + date |
| Dark mode | `_includes/header.html`, `assets/styles.scss` | `data-theme` script present |
| Projects list | `_includes/projects.html`, `_config.yml` | section renders (cards need GitHub metadata) |
| Syntax highlighting | `_sass/_highlight-syntax.scss` | `highlight` class in code posts |
