# Firewall role

Installs and activates UFW only after checking the actual SSH management source,
the isolated target address, the console recovery flag, and explicit SSH/HTTP
allow rules. Both services are limited to the VirtualBox host-only
`192.168.56.0/24` network. The role immediately retests both SSH identities and
HTTP after activation.
