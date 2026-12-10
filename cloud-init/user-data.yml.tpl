#cloud-config
users:
  - default
  - name: ${admin_account}
    gecos: HPC System Admin
    groups: sudo, adm
    shell: /bin/bash
    sudo: ALL=(ALL) NOPASSWD:ALL
    lock_passwd: false
    passwd: ${admin_password}
    ssh_authorized_keys:
      - ${admin_ssh_key}