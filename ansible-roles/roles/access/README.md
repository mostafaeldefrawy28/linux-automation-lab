# Access role

Creates a dedicated key-only administrator and a standard user, applies a validated
least-privilege sudo policy, and installs an SSH hardening drop-in. It proves the
new administrator key before disabling password authentication and verifies both
administrator and Vagrant key access after reloading SSH.
