# Step 4: Deploy Twingate, Nginx Proxy Manager and NetBox

Needs Step 3 finished. Run in WSL from `network01v`.

## 4.1 Create the local .env files (never committed)
    [ -e docker/netbox/.env ] || for v in SECRET_KEY API_TOKEN_PEPPER_1 DB_PASSWORD REDIS_PASSWORD REDIS_CACHE_PASSWORD; do echo "$v=$(openssl rand -hex 32)"; done > docker/netbox/.env
    touch docker/npm/.env
    cp -n docker/twingate/.env.example docker/twingate/.env

Fill `docker/twingate/.env` with a **new** token pair from the Twingate Admin
Console (add a connector, choose manual/Docker). Back up the NetBox `.env` in your
password manager: changing DB_PASSWORD later breaks the existing database.

    git status

No `.env` file (other than `.env.example`) may be listed.

## 4.2 Deploy
    cd ansible
    ansible-playbook -i inventory.ini deploy.yml --syntax-check
    ansible-playbook -i inventory.ini deploy.yml

The first NetBox start runs database migrations and can take several minutes.

## 4.3 Create the NetBox admin
    ssh -t ansible@192.168.10.112 'sudo docker compose --project-directory /opt/stacks/netbox -f /opt/stacks/netbox/compose.yml exec netbox /opt/netbox/netbox/manage.py createsuperuser'

## 4.4 Check
- Twingate: the connector shows online in the Admin Console.
- Nginx Proxy Manager: http://192.168.10.112:81 (create the admin account right away).
- NetBox: http://192.168.10.112:8000 (plain HTTP until we proxy it through NPM).

In NPM, a proxy host for NetBox forwards to `netbox` port `8080`.
