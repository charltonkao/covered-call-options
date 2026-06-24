# Tiny static-file image: nginx serving the self-contained covered-call app.
FROM nginx:alpine

# The app is one self-contained HTML file (option data is embedded inline).
COPY index.html /usr/share/nginx/html/index.html

EXPOSE 80
