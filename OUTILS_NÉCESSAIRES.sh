sudo apt install -y openssl

sudo apt install -y awscli
aws configure

curl https://rclone.org/install.sh | sudo bash
rclone config

export BACKUP_ENCRYPT_KEY="MotDePasseUltraSecret256"


