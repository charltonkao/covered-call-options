# nginx image: serves the self-contained covered-call app and proxies live
# option chains from CBOE (so the browser can fetch any ticker same-origin).
FROM nginx:alpine

# The app: one self-contained HTML file (AMD snapshot embedded inline).
COPY index.html /usr/share/nginx/html/index.html

# Site config: static serving + /chain/<TICKER>.json -> CBOE proxy.
COPY default.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
