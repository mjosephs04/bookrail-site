FROM nginx:alpine

# Cloud Run injects PORT. 8080 is the local default.
ENV PORT=8080

# Substitute only PORT. Leaving the filter off would let envsubst rewrite
# nginx variables such as $uri whenever a same-named environment variable exists.
ENV NGINX_ENVSUBST_FILTER=^PORT$

COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY nginx/security-headers.conf /etc/nginx/security-headers.conf
COPY site.config /etc/nginx/site.config
COPY public/ /usr/share/nginx/html/

EXPOSE 8080
