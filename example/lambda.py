def handler(event, context):
    print("Scheduled Lambda Managed Instance PoC running")
    print("Event received:", event)

    return {
        "statusCode": 200,
        "message": "Lambda executed successfully in managed environment"
    }
