# NGINX role

Installs NGINX, deploys a managed virtual host and static landing page, validates
the complete configuration before reload, and asserts the service and HTTP
response. Inventory variables define the document root, port, page title, and
expected content marker.
