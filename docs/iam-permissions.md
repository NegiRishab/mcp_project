# IAM permissions for local investigation

Run the diagnostic CLI locally with a dedicated AWS CLI identity/role, not broad administrator credentials. Replace the model resource if you select another model.

## Read-only diagnostic policy

EC2, CloudWatch, ELBv2 and RDS Describe APIs generally require Resource: *; this policy grants no write actions.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadDevSyncOperationalInventory",
      "Effect": "Allow",
      "Action": [
        "ec2:DescribeInstances",
        "ec2:DescribeInstanceStatus",
        "cloudwatch:DescribeAlarms",
        "cloudwatch:GetMetricData",
        "elasticloadbalancing:DescribeLoadBalancers",
        "elasticloadbalancing:DescribeTags",
        "elasticloadbalancing:DescribeTargetGroups",
        "elasticloadbalancing:DescribeTargetHealth",
        "rds:DescribeDBInstances"
      ],
      "Resource": "*"
    },
    {
      "Sid": "InvokeSelectedBedrockModel",
      "Effect": "Allow",
      "Action": "bedrock:InvokeModel",
      "Resource": [
        "arn:aws:bedrock:ap-southeast-2:ACCOUNT_ID:inference-profile/apac.amazon.nova-lite-v1:0",
        "arn:aws:bedrock:ap-northeast-1::foundation-model/amazon.nova-lite-v1:0",
        "arn:aws:bedrock:ap-northeast-2::foundation-model/amazon.nova-lite-v1:0",
        "arn:aws:bedrock:ap-northeast-3::foundation-model/amazon.nova-lite-v1:0",
        "arn:aws:bedrock:ap-south-1::foundation-model/amazon.nova-lite-v1:0",
        "arn:aws:bedrock:ap-southeast-1::foundation-model/amazon.nova-lite-v1:0",
        "arn:aws:bedrock:ap-southeast-2::foundation-model/amazon.nova-lite-v1:0"
      ]
    }
  ]
}
```

If the model is invoked through an inference profile, scope Bedrock access to the exact inference-profile ARN and any model ARNs required by that profile. Do not add bedrock:InvokeModelWithResponseStream unless streaming is implemented.

## CloudWatch Agent instance role

The Terraform configuration also creates a dedicated Lambda execution role for event-driven investigations. It grants read-only EC2, CloudWatch, ELBv2 and RDS Describe/GetMetricData access, Bedrock invocation for the configured APAC inference profile and destination model resources, SNS Publish to the project topic, and basic Lambda log permissions. It does not grant infrastructure mutation permissions.

The Terraform EC2 role already attaches:
- AmazonSSMManagedInstanceCore
- CloudWatchAgentServerPolicy

The agent publishes custom host metrics and sends configured host logs using the EC2 instance role. Do not add static access keys to EC2.

## Local verification

```bash
aws sts get-caller-identity --profile stack-of-dreams
aws bedrock list-inference-profiles --region ap-southeast-2 --type-equals SYSTEM_DEFINED --profile stack-of-dreams
aws bedrock get-inference-profile --inference-profile-identifier apac.amazon.nova-lite-v1:0 --region ap-southeast-2 --profile stack-of-dreams
```

Confirm the APAC profile is active and review its destination Regions. Cross-Region inference may route requests outside ap-southeast-2; review your data-residency requirements before use. Model invocation access must also be enabled in the account.

This is a policy template. Have the AWS account owner review it before attaching it to an identity.
