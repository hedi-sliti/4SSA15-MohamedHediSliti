# Registre Docker prive avec authentification (htpasswd)
FROM registry:2
COPY htpasswd /auth/htpasswd
ENV REGISTRY_AUTH=htpasswd \
    REGISTRY_AUTH_HTPASSWD_REALM="Registre prive 4SSA15" \
    REGISTRY_AUTH_HTPASSWD_PATH=/auth/htpasswd \
    REGISTRY_STORAGE_DELETE_ENABLED=true
