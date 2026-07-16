$KEY = $env:BACKUP_ENCRYPT_KEY
$ENC_FILE = "/chemin/backup.dump.enc"
$DUMP_FILE = "/tmp/restore.dump"

openssl enc -d -aes-256-cbc `
    -in $ENC_FILE `
    -out $DUMP_FILE `
    -pass pass:$KEY

pg_restore -d ma_base -c $DUMP_FILE

Remove-Item $DUMP_FILE -Force

