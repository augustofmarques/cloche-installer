# Force the graphical installer so the user can select the target disk
graphical

lang en_US.UTF-8
keyboard us
timezone UTC

# Activate network immediately to pull the OCI image during setup
network --bootproto=dhcp --device=link --activate
ostreecontainer --url=ghcr.io/cloche-project/cloche-standard-plasma
# Create the default admin account. 
# Replace the hash below with the output of 'openssl passwd -6'
user --name=sysadmin --groups=wheel --password=$6$dummyhash$Vq1... --iscrypted
services --enabled=sshd
