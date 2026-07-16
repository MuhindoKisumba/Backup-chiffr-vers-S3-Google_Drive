# BACKUP POSTGRESQL CHIFFRÉ + S3

$PG_DB = "ma_base"
$BACKUP_DIR = "/tmp/pg_backup"
$DATE = Get-Date -Format "yyyy-MM-dd_HH-mm"

$DUMP_FILE = "$BACKUP_DIR/$PG_DB-$DATE.dump"
$ENC_FILE  = "$DUMP_FILE.enc"

$S3_BUCKET = "s3://mon-bucket-postgres"

$KEY = $env:BACKUP_ENCRYPT_KEY

if (-not $KEY) {
    throw "Clé de chiffrement absente"
}

mkdir $BACKUP_DIR -Force | Out-Null

# ackup
pg_dump -Fc -f $DUMP_FILE $PG_DB

if ($LASTEXITCODE -ne 0) { exit 1 }

# Chiffrement AES-256
openssl enc -aes-256-cbc -salt `
    -in $DUMP_FILE `
    -out $ENC_FILE `
    -pass pass:$KEY

if ($LASTEXITCODE -ne 0) { exit 1 }

# Upload S3
aws s3 cp $ENC_FILE $S3_BUCKET/

if ($LASTEXITCODE -ne 0) { exit 1 }

# Nettoyage
Remove-Item $DUMP_FILE, $ENC_FILE -Force

Write-Output "Backup chiffré envoyé vers S3"

