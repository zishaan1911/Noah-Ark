# Infrastructure

The demo deploys the whole stack on one AWS VM:

- `aws/`: Terraform/OpenTofu for an EC2 instance, Elastic IP and a Bedrock instance role. This is the AWS path: the
  backend and the web frontends all run on that host.
- `cloud/`: Docker Compose overrides and Caddy config the AWS host runs (HTTPS in front of the broker, the SOS API
  and the static site).
- `local/`: the Mosquitto config the local `compose.yaml` uses.

AWS CDK stacks (IoT Core, API Gateway + Lambdas, Bedrock agent and knowledge base, DynamoDB/Timestream/S3, Location
Service, Amplify) are **planned, not built**. The local stack stands in for them; the service list is in the root
`README.md`. `aws/` is the lift-and-shift step that hosts the existing code on AWS now.
