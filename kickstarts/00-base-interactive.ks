# Force the graphical installer so the user can select the target disk
graphical

lang en_US.UTF-8
keyboard us
timezone UTC

# Activate network immediately to pull the OCI image during setup
network --bootproto=dhcp --device=link --activate
