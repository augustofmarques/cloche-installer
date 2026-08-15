# Create the default admin account. 
# Replace the hash below with the output of 'openssl passwd -6'
user --name=sysadmin --groups=wheel --password=$6$dummyhash$Vq1... --iscrypted
services --enabled=sshd
