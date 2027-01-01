# ============================================================
# Neon Raid -- Static Game Image
# Pure single-file HTML/CSS/JS game served via Nginx
# ============================================================
# The base image can be overridden with a mirror via build-arg, e.g.:
#   docker build \
#     --build-arg NGINX_IMAGE=docker.m.daocloud.io/library/nginx:1.27-alpine \
#     -t neon-raid .
ARG NGINX_IMAGE=nginx:1.27-alpine
FROM ${NGINX_IMAGE}

# Replace the default server block with the custom site config
# (This file only contains server {} and is included by /etc/nginx/nginx.conf's http block)
RUN rm -f /etc/nginx/conf.d/default.conf
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy the single-file game
COPY index.html /usr/share/nginx/html/index.html

# Container healthcheck: /healthz is provided in nginx.conf
# Alpine includes BusyBox wget, so no need to install curl
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1/healthz >/dev/null 2>&1 || exit 1

EXPOSE 80

# Run Nginx in the foreground (container main process)
CMD ["nginx", "-g", "daemon off;"]
