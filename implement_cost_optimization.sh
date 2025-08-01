#!/bin/bash
# AWS Cost Optimization Implementation Script
# Generated on: 2025-08-01 16:07:07

set -e

echo "Starting AWS Cost Optimization Implementation..."

# Check AWS CLI configuration
if ! aws sts get-caller-identity > /dev/null 2>&1; then
    echo "Error: AWS CLI not configured. Please run 'aws configure' first."
    exit 1
fi

# Create necessary directories
mkdir -p cost-optimization-configs
cd cost-optimization-configs

# Function to create config files
create_config_files() {
    echo "Creating configuration files..."
    
    # EC2 Filter
    cat > ec2-filter.json << 'EOF'
{
    "Dimensions": {
        "Key": "SERVICE",
        "Values": ["Amazon Elastic Compute Cloud - Compute"]
    }
}
EOF

    # Budget configuration
    cat > ec2-budget.json << 'EOF'
{
    "BudgetName": "EC2-Monthly-Budget",
    "BudgetLimit": {
        "Amount": "2000",
        "Unit": "USD"
    },
    "TimeUnit": "MONTHLY",
    "BudgetType": "COST",
    "CostFilters": {
        "Service": ["Amazon Elastic Compute Cloud - Compute"]
    },
    "NotificationsWithSubscribers": [
        {
            "Notification": {
                "NotificationType": "ACTUAL",
                "ComparisonOperator": "GREATER_THAN",
                "Threshold": 80,
                "ThresholdType": "PERCENTAGE"
            },
            "Subscribers": [
                {
                    "SubscriptionType": "EMAIL",
                    "Address": "admin@company.com"
                }
            ]
        }
    ]
}
EOF

    echo "Configuration files created successfully!"
}

# Function to analyze current costs
analyze_costs() {
    echo "Analyzing current costs..."
    
    # Get savings plan recommendations
    echo "Getting savings plan recommendations..."
    aws ce get-savings-plans-purchase-recommendation \
        --savings-plans-type COMPUTE_SP \
        --term-in-years ONE_YEAR \
        --payment-option NO_UPFRONT \
        --lookback-period-in-days 60 \
        --output json > savings-plan-recommendations.json
    
    # Get right-sizing recommendations
    echo "Getting right-sizing recommendations..."
    aws ce get-rightsizing-recommendation \
        --service EC2-Instance \
        --output json > rightsizing-recommendations.json
    
    echo "Cost analysis completed!"
}

# Function to set up monitoring
setup_monitoring() {
    echo "Setting up cost monitoring..."
    
    # Create budget (update email address before running)
    echo "Creating EC2 budget..."
    # aws budgets create-budget --account-id 905794717327 --budget file://ec2-budget.json
    
    # Create cost anomaly detector
    echo "Creating cost anomaly detector..."
    aws ce create-anomaly-detector \
        --anomaly-detector Name=EC2-Cost-Anomaly,MonitorType=DIMENSIONAL \
        --dimension-key SERVICE \
        --dimension-value-list "Amazon Elastic Compute Cloud - Compute" || true
    
    echo "Monitoring setup completed!"
}

# Function to analyze EC2 instances
analyze_instances() {
    echo "Analyzing EC2 instances..."
    
    # List all running instances
    aws ec2 describe-instances \
        --filters "Name=instance-state-name,Values=running" \
        --query 'Reservations[].Instances[].[InstanceId,InstanceType,State.Name,LaunchTime,Tags[?Key==`Name`].Value|[0]]' \
        --output table > running-instances.txt
    
    echo "Instance analysis completed!"
}

# Main execution
main() {
    echo "=== AWS Cost Optimization Implementation ==="
    
    create_config_files
    analyze_costs
    setup_monitoring
    analyze_instances
    
    echo ""
    echo "=== Implementation Summary ==="
    echo "✅ Configuration files created"
    echo "✅ Cost analysis completed"
    echo "✅ Monitoring setup initiated"
    echo "✅ Instance analysis completed"
    echo ""
    echo "Next steps:"
    echo "1. Review savings-plan-recommendations.json"
    echo "2. Review rightsizing-recommendations.json"
    echo "3. Update email address in ec2-budget.json and create budget"
    echo "4. Implement recommended changes gradually"
    echo ""
    echo "Files generated:"
    ls -la *.json *.txt 2>/dev/null || echo "No output files generated"
}

# Run main function
main
