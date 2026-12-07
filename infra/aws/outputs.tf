output "public_ip" {
  value = aws_eip.ark.public_ip
}

output "domain" {
  value = local.domain
}

output "site_url" {
  description = "Landing page; Ark Command is at /command/."
  value       = "https://${local.domain}/"
}

output "mqtt_url" {
  value = "wss://${local.domain}/mqtt"
}

output "api_url" {
  description = "Build the Android app with -PapiUrl=<this>."
  value       = "https://${local.domain}/v1"
}

output "health_check" {
  value = "curl https://${local.domain}/v1/health"
}

output "ssh" {
  value = "ssh ubuntu@${aws_eip.ark.public_ip}"
}

output "setup_log" {
  value = "ssh ubuntu@${aws_eip.ark.public_ip} sudo tail -f /var/log/noah-ark-setup.log"
}

output "next_steps" {
  value = <<EOT
1. Wait for the setup log to print NOAH ARK READY (about 10-20 minutes on first boot):
   ssh ubuntu@${aws_eip.ark.public_ip} sudo tail -f /var/log/noah-ark-setup.log
2. Check the API: curl https://${local.domain}/v1/health
3. Open the landing page: https://${local.domain}/
4. Open Ark Command once with the operator key: https://${local.domain}/command/?key=<operator_password>#/fleet
5. Build the Android APK against this host:
   cd apps/sos-mobile && ./gradlew assembleDebug -PapiUrl=https://${local.domain}/v1
EOT
}
