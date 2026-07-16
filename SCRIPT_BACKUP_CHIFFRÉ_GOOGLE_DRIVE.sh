# BACKUP POSTGRESQL CHIFFRÉ + GDRIVE

$PG_DB = "ma_base"
$BACKUP_DIR = "/tmp/pg_backup"
$DATE = Get-Date -Format "yyyy-MM-dd_HH-mm"

$DUMP_FILE = "$BACKUP_DIR/$PG_DB-$DATE.dump"
$ENC_FILE  = "$DUMP_FILE.enc"

$GDRIVE_REMOTE = "gdrive:PostgreSQL"

$KEY = $env:BACKUP_ENCRYPT_KEY

mkdir $BACKUP_DIR -Force | Out-Null

pg_dump -Fc -f $DUMP_FILE $PG_DB
if ($LASTEXITCODE -ne 0) { exit 1 }

openssl enc -aes-256-cbc -salt `
    -in $DUMP_FILE `
    -out $ENC_FILE `
    -pass pass:$KEY
if ($LASTEXITCODE -ne 0) { exit 1 }

rclone copy $ENC_FILE $GDRIVE_REMOTE
if ($LASTEXITCODE -ne 0) { exit 1 }

Remove-Item $DUMP_FILE, $ENC_FILE -Force

Write-Output "Backup chiffré envoyé vers Google Drive"

