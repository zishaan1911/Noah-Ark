output "public_ip" {
  value = aws_eip.ark.public_ip
}

output "domain" {
  value = local.domain
}

output "mqtt_url" {
  description = "Set this as the MQTT_URL repository variable for the Pages workflow."
  value       = "wss://${local.domain}/mqtt"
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
3. Point the Pages dashboard at this host:
   gh variable set MQTT_URL --body "wss://${local.domain}/mqtt"
4. Build the Android APK against this host:
   cd apps/sos-mobile && ./gradlew assembleDebug -PapiUrl=https://${local.domain}/v1
5. Open the dashboard once with the operator key: https://zishaan1911.github.io/Noah-Ark/command/?key=<operator_password>#/fleet
EOT
}
