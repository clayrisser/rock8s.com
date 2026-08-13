# rock8s.com

> rock8s official website

A single client-rendered page. React on Vite, deployed to GitLab Pages by
`.gitlab-ci.yml` on every push to `main`.

![rock8s.com](docs/scrot.png)

## Getting started

```sh
make prepare   # once per machine: asdf toolchain from .tool-versions, then pnpm install
make build     # vite build -> dist/
make serve     # serves dist/ on WEB_PORT (default 3000)
make dev       # vite dev server with hot reload
```

## Targets

| target      | what it does                                                       |
| ----------- | ------------------------------------------------------------------ |
| `prepare`   | Installs the toolchain and dependencies. Run once per machine.     |
| `configure` | Checks that every required tool is on PATH.                        |
| `build`     | Production build into `dist/`.                                     |
| `serve`     | Serves the built site.                                             |
| `dev`       | Dev server with hot reload.                                        |
| `format`    | oxfmt over JS, shfmt over shell.                                   |
| `lint`      | oxlint + format checks.                                            |
| `test/e2e`  | Builds, serves on `E2E_PORT`, and runs the bats suite in `tests/`. |
| `count`     | cloc over tracked files.                                           |
| `clean`     | Removes `dist/`.                                                   |
| `purge`     | `clean` plus everything untracked.                                 |

`make test/e2e` drives a real browser for the assertions that need a rendered
DOM. Those three tests skip when neither Chrome nor Chromium is available;
set `CHROME` to point at a binary somewhere unusual.

## Deploying

GitLab Pages publishes whatever the `pages` job leaves in `public/`. Vite builds
to `dist/` and copies `public/` into it along the way, so the job swaps the two
directories at the end. Nothing else in the repo depends on that layout.

## Credits

The layout started from [Arun Kumar's coming-soon template](https://github.com/arkn98/coming-soon)
(see `NOTES`). Fonts are IBM Plex Sans under the OFL; social icons are Font Awesome.
