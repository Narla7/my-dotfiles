# Deployment

This is a static site: no build step, no framework, no dependencies. Deploy the
contents of this directory directly to Cloudflare Pages.

| Item | Value |
| --- | --- |
| Pages project | `reckonershell` |
| Production URL | https://reckonershell.pages.dev |
| Publish directory | this directory (`.`) — `index.html` is the entry point |
| Production branch | `main` |

## Deploy

Run from this directory:

```bash
npx -y wrangler@latest pages deploy . \
  --project-name reckonershell \
  --branch main \
  --commit-dirty=true
```

Wrangler prints a deployment-specific URL (for example
`https://<hash>.reckonershell.pages.dev`) and promotes it to the production
alias because the branch is `main`.

### Credentials

Wrangler needs a Cloudflare credential with **Pages: Edit** permission. Use
whichever is available:

1. **Wrangler OAuth** (interactive, opens a browser):

   ```bash
   npx -y wrangler@latest login
   ```

2. **API token** (CI / non-interactive):

   ```bash
   export CLOUDFLARE_API_TOKEN="<token-with-pages-edit>"
   ```

3. **The `cf` CLI's existing login on this machine.** `cf` stores an OAuth
   token; pass it through the environment without printing it:

   ```bash
   export CLOUDFLARE_API_TOKEN="$(
     python3 -c 'import json,os;print(json.load(open(os.path.expanduser("~/.config/cloudflare/config/default.json")))["oauth_token"])'
   )"
   ```

   If this fails with an auth error, refresh the login with
   `cf auth login --no-browser` and complete the device flow.

Do not echo, commit, or paste the token anywhere.

## Verify

```bash
curl -sS -o /dev/null -w '%{http_code}\n' https://reckonershell.pages.dev/
curl -sS https://reckonershell.pages.dev/ | grep -o '<title>[^<]*'
```

Expected: `200` and `<title>Reckoner / Hyprland shell`.

Spot-check an asset as well:

```bash
curl -sS -o /dev/null -w '%{http_code}\n' https://reckonershell.pages.dev/assets/screens/media.webp
```

## Notes for agents

- **Do not run `cf pages deploy`.** The `cf` CLI explicitly rejects legacy
  Pages deployments and tells you to use Wrangler.
- **Do not run `cf deploy .`** for this site. That creates a Workers static
  assets project with a `*.workers.dev` URL, not the Pages project.
- **No build.** Upload `index.html`, `styles.css`, `app.js`, `health`, and
  `assets/` as-is. There is no `package.json` and nothing to install.
- **If the project is missing**, create it first:

  ```bash
  cf pages create --name reckonershell --production-branch main
  ```

  The `reckonershell.pages.dev` subdomain is already assigned to this project;
  recreating it may produce a suffixed subdomain instead.
- Deployments are atomic. A failed upload leaves the previous deployment live.
- Keep secrets, credentials, and personal data out of this directory; every
  file here is publicly served.
