import os
import time
import uuid
import boto3
from botocore.exceptions import ClientError

def main():
    table_name = os.getenv("DYNAMODB_TABLE", "eks-irsa-demo-table")
    region = os.getenv("AWS_REGION", "ap-southeast-2")
    
    print(f"Initializing DynamoDB client for region: {region}...")
    print(f"Targeting table: {table_name}")
    
    # Boto3 automatically picks up the temporary credentials provided by IRSA
    # via the OIDC Web Identity Token file and AWS_ROLE_ARN env vars.
    try:
        dynamodb = boto3.resource('dynamodb', region_name=region)
        table = dynamodb.Table(table_name)
    except Exception as e:
        print(f"Error initializing DynamoDB resource: {e}")
        return

    item_id = str(uuid.uuid4())
    print(f"Generated test item ID: {item_id}")
    
    # 1. PutItem
    print("\n--- 1. Performing PutItem ---")
    try:
        response = table.put_item(
            Item={
                'id': item_id,
                'status': 'inserted',
                'timestamp': int(time.time()),
                'payload': 'Hello from EKS IRSA Pod!'
            }
        )
        print(f"PutItem succeeded! Response Status Code: {response.get('ResponseMetadata', {}).get('HTTPStatusCode')}")
    except ClientError as e:
        print(f"PutItem failed: {e.response['Error']['Message']}")
        return
    except Exception as e:
        print(f"Unexpected error during PutItem: {e}")
        return
        
    # 2. GetItem
    print("\n--- 2. Performing GetItem ---")
    try:
        response = table.get_item(
            Key={
                'id': item_id
            }
        )
        item = response.get('Item')
        if item:
            print(f"GetItem succeeded! Retrieved item: {item}")
        else:
            print("GetItem failed. Item not found.")
            return
    except ClientError as e:
        print(f"GetItem failed: {e.response['Error']['Message']}")
        return
    except Exception as e:
        print(f"Unexpected error during GetItem: {e}")
        return

    # 3. UpdateItem
    print("\n--- 3. Performing UpdateItem ---")
    try:
        response = table.update_item(
            Key={
                'id': item_id
            },
            UpdateExpression="set #status = :s, #updated = :u",
            ExpressionAttributeNames={
                '#status': 'status',
                '#updated': 'updated_timestamp'
            },
            ExpressionAttributeValues={
                ':s': 'updated',
                ':u': int(time.time())
            },
            ReturnValues="UPDATED_NEW"
        )
        print(f"UpdateItem succeeded! Updated attributes: {response.get('Attributes')}")
    except ClientError as e:
        print(f"UpdateItem failed: {e.response['Error']['Message']}")
        return
    except Exception as e:
        print(f"Unexpected error during UpdateItem: {e}")
        return

    # 4. Final GetItem to verify update
    print("\n--- 4. Verifying update with GetItem ---")
    try:
        response = table.get_item(
            Key={
                'id': item_id
            }
        )
        print(f"Final GetItem retrieved: {response.get('Item')}")
    except ClientError as e:
        print(f"Final GetItem failed: {e.response['Error']['Message']}")
        return
    except Exception as e:
        print(f"Unexpected error during final GetItem: {e}")
        return

    print("\n--- All DynamoDB operations completed successfully! ---")
    
    # Keep pod alive for inspection
    print("Sleeping indefinitely to allow pod inspection...")
    while True:
        time.sleep(3600)

if __name__ == "__main__":
    main()
