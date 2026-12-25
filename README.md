# dhscanner-docs

Source for https://dhscanner.org (mkdocs-material, served as static files by nginx).

## Local preview

```
pip install -r requirements.txt
mkdocs serve
```

## Deploy

From WSL, with the Hostinger key at `~/.ssh/hostinger_ed25519`:

```
./deploy.sh          # build and upload site/
./deploy.sh nginx    # also push nginx/dhscanner.org.conf and reload nginx
```

TLS is a Let's Encrypt certificate (certbot, auto-renewed on the server).
