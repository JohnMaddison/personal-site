# johnmaddison.se

Source for my public CV page: **<https://johnmaddison.se/>**

It is a single static HTML page served by a hardened nginx container and published through a Cloudflare tunnel.

## Cloudflare Pages

`build-static.sh` builds the same page into `dist/` for Cloudflare Pages, as an alternative to the nginx container.

- Build command: `bash build-static.sh`
- Build output directory: `dist`
- Build variables: the `CONTACT_*` and `COMPANY_*` values from `.env.example` (not `TUNNEL_TOKEN`)

Security headers for Pages are in `src/_headers`.
