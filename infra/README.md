# Infrastructure

The demo deploy path is **one free VM + GitHub Pages**, not AWS CDK:

- `cloud/`: Docker Compose overrides for the demo VM (Caddy HTTPS in front of the broker and the SOS API) and
  Terraform/OpenTofu for an Oracle Cloud Always Free VM. This is what `infra/cloud/oci/main.tf` creates and
  `cloud-init.yaml` sets up on first boot.
- `local/`: the Mosquitto config the local `compose.yaml` uses.

AWS CDK stacks (IoT Core, API Gateway + Lambdas, Bedrock agent and knowledge base, DynamoDB/Timestream/S3, Location
Service, Amplify) are **planned, not built**. The local stack stands in for them; the service list is in the root
`README.md`.
