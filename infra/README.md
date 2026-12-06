# Infrastructure

The demo deploy paths run the same stack on one VM, with the web frontends on GitHub Pages:

- `aws/`: Terraform/OpenTofu for an EC2 instance, Elastic IP and a Bedrock instance role. This is the AWS path; the
  frontends stay on GitHub Pages.
- `cloud/`: Docker Compose overrides for the demo VM (Caddy HTTPS in front of the broker and the SOS API) and
  Terraform/OpenTofu for an Oracle Cloud Always Free VM (`cloud/oci/main.tf`, `cloud-init.yaml`).
- `local/`: the Mosquitto config the local `compose.yaml` uses.

AWS CDK stacks (IoT Core, API Gateway + Lambdas, Bedrock agent and knowledge base, DynamoDB/Timestream/S3, Location
Service, Amplify) are **planned, not built**. The local stack stands in for them; the service list is in the root
`README.md`. `aws/` is the lift-and-shift step that hosts the existing code on AWS now.
