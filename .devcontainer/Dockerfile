FROM mcr.microsoft.com/devcontainers/base:trixie

ARG DEBIAN_FRONTEND=noninteractive

# PostgreSQL client tools must match the server major version (postgres:16.x, see ../Dockerfile);
# scripts/envs/*/.env reference /usr/lib/postgresql/16/bin/pg_{dump,restore}, so install them from PGDG.
ARG PG_MAJOR=16
RUN install -d /usr/share/postgresql-common/pgdg \
    && curl -fsSL -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc https://www.postgresql.org/media/keys/ACCC4CF8.asc \
    && . /etc/os-release \
    && echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" \
        > /etc/apt/sources.list.d/pgdg.list \
    && apt-get update \
    && apt-get install --no-install-recommends -y \
        postgresql-client-${PG_MAJOR} \
        make \
    && apt-get clean -y \
    && rm -rf /var/lib/apt/lists/* /var/cache/apt/*
