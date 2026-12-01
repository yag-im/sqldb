# sqldb

## Development

### Prerequisite

Create `secrets.env` file in the project directory (where .evn file resides):

    POSTGRES_PASSWORD=***VALUE***
    YAG_PASSWORD=***VALUE***

`YAG_PASSWORD` is the password of the `yag` user (`YAG_USER` in `.env`). This single user is used by all services and
owns the `yag` DB, its schemas and all objects in it, so no extra grants are needed. `postgres` is only used for
administrative tasks (dump/restore, releases, extensions).

Create scripts/env/{env}/secrets.env files:

    PGPASSWORD=***VALUE***

Make sure PGPASSWORD coincides with POSTGRES_PASSWORD from `secrets.env` in the project's folder.

Create DB structure and run the SQL server instance:

    make docker-build
    make docker-run

You'll need `psql` tool to be installed to proceed with init DB tables.

### Init DB tables

This procedure should be run periodically (after scraper's generated data (e.g. igdb) updates):

    cd scripts
    ./update_tables.sh {env}

At that point, any existing records in `games.releases` table will become invaliated, so you need to refresh
`games.releases` table from the [ports](https://github.com/yag-im/ports) project:

    cd scripts
    ./upsert_releases.sh {env}

TODO: Never delete entries from the prod games.releases table — doing so will break all existing public external links!

TODO: Switch to ID-agnostic URLs. The challenge with this approach is that, for example, the slug typically refers to a
group of games, whereas yag.im focuses on individual releases (year/OS) identified by unique IDs.
Using UUIDs might be a viable path forward, but URLs will look ugly.

### Migrate data from prod DB to local DB

    docker stop yag-sqldb
    make clean
    make docker-build
    make docker-run
    cd scripts
    ./dump_db.sh prod

    ls ~/yag/data/sqldb/dumps
    ./restore_db.sh local CHANGEME***1780260958***CHANGEME

    # in local DB:
    # update jukebox nodes
    TRUNCATE cluster.jukebox_nodes;
    INSERT INTO cluster.jukebox_nodes(uuid, private_ip, public_ip, region, node_type, flavor, created_ts)
    VALUES (
        'f973b9a3-2d9b-4168-bbff-a9fa1d1bc5dc',
        '172.17.0.1',
        '172.17.0.1',
        'us-west-1',
        'dedicated',
        'rise-3',
        '2026-01-01 00:00:00');

    # drop sessions
    TRUNCATE sessions.sessions;

### Reinit DB (structure only)

    kubectl scale sts sqldb-stateful-set -n default --replicas=0
    kubectl delete pvc sqldb-data-pvc -n default
    # will re-create PVC
    ./update.sh
    kubectl scale sts sqldb-stateful-set -n default --replicas=1

Now run dump_db/restore_db from scripts.

Dumps are data-only, so restoring them doesn't change ownership: all objects remain owned by `yag` (as created by the
init scripts). Restore must be run as `postgres` (`DB_USERNAME`), since `--disable-triggers` requires superuser.

### Releases

Release scripts in `releases/` are run as `postgres`. Objects created by them must be owned by `yag`, so start such
scripts with `SET ROLE yag;` (or `ALTER ... OWNER TO yag` afterwards).

