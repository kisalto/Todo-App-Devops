output "app_public_ip" {
  description = "IP público fixo da VM da aplicação"
  value       = aws_eip.app.public_ip
}

output "app_private_ip" {
  description = "IP privado da VM da aplicação"
  value       = aws_instance.app.private_ip
}

output "db_public_ip" {
  description = "Só para o Ansible acessar por SSH (a porta 27017 não é pública)"
  value       = aws_instance.db.public_ip
}

output "db_private_ip" {
  description = "Endereço que a API usa para falar com o MongoDB"
  value       = aws_instance.db.private_ip
}

output "app_url_http" {
  value = "http://${aws_eip.app.public_ip}"
}

output "app_url_https_sslip" {
  description = "Domínio gratuito sslip.io, permite certificado Let's Encrypt sem domínio próprio"
  value       = "https://${replace(aws_eip.app.public_ip, ".", "-")}.sslip.io"
}

output "backup_bucket" {
  value = aws_s3_bucket.backup.bucket
}

output "mongo_volume_device" {
  description = "Na t3 o disco aparece como /dev/nvme1n1 dentro da VM"
  value       = aws_volume_attachment.mongo_data.device_name
}