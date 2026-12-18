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

The Terraform EC2 role already attaches:
- AmazonSSMManagedInstanceCore
- CloudWatchAgentServerPolicy

The agent publishes custom host metrics and sends configured host logs using the EC2 instance role. Do not add static access keys to EC2.

## Local verification

```bash
aws sts get-caller-identity --profile stack-of-dreams
aws bedrock list-foundation-models --region ap-southeast-2 --profile stack-of-dreams
```

Listing the model catalog does not guarantee that invocation access is enabled. Confirm model availability/access in the Bedrock console and run a focused test invocation only after reviewing cost and permissions.

This is a policy template. Have the AWS account owner review it before attaching it to an identity.
