#!/bin/bash

set -e

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
  CREATE USER $YAG_USER WITH NOSUPERUSER NOCREATEDB NOCREATEROLE INHERIT ENCRYPTED PASSWORD '$YAG_PASSWORD';

  CREATE DATABASE $YAG_DB WITH OWNER = "$YAG_USER" ENCODING = 'UTF8';
  REVOKE ALL ON DATABASE $YAG_DB FROM public;
EOSQL

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$YAG_DB" <<-EOSQL
  -- requires superuser
  CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

  -- everything below (and in the subsequent init scripts) is created and owned by the $YAG_USER user
  SET ROLE $YAG_USER;
  CREATE SCHEMA accounts;
  CREATE SCHEMA games;
  CREATE SCHEMA sessions;
  CREATE SCHEMA stats;
  CREATE SCHEMA cluster;
EOSQL
