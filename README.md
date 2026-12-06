# johnmaddison.se

Source for my public CV page: **<https://johnmaddison.se/>**

It is a single static HTML page served by a hardened nginx container and published through a Cloudflare tunnel.

## Cloudflare

`build-static.sh` builds the same page into `dist/` for Cloudflare Workers static hosting, as an alternative to the nginx container. `wrangler.jsonc` tells Cloudflare to serve `dist/`.

- Build command: `bash build-static.sh`
- Deploy command: `npx wrangler deploy`
- Build variables: the `CONTACT_*` and `COMPANY_*` values from `.env.example` (not `TUNNEL_TOKEN`)

Security headers are in `src/_headers`.
