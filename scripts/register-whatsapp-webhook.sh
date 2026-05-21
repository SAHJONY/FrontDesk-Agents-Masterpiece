#!/bin/bash
# Register WhatsApp Business webhook with Meta Graph API
#
# Prerequisites: set the following environment variables before running:
#   META_APP_ID            - Your Meta App ID
#   META_APP_SECRET        - Your Meta App Secret
#   ACCESS_TOKEN           - A Page Access Token with whatsapp_business_manage permission
#   WHATSAPP_PHONE_NUMBER_ID - The WhatsApp Business Phone Number ID
#   WEBHOOK_URL            - Public URL where Meta will POST events (e.g., https://yourdomain.com/api/whatsapp/webhook)
#   VERIFY_TOKEN           - Random string you will use to verify the webhook

set -e

if [[ -z "$META_APP_ID" || -z "$META_APP_SECRET" || -z "$ACCESS_TOKEN" || -z "$WHATSAPP_PHONE_NUMBER_ID" || -z "$WEBHOOK_URL" || -z "$VERIFY_TOKEN" ]]; then
  echo "Missing required env vars. Set META_APP_ID, META_APP_SECRET, ACCESS_TOKEN, WHATSAPP_PHONE_NUMBER_ID, WEBHOOK_URL, VERIFY_TOKEN."
  exit 1
fi

# Get app access token (optional, not needed if you already have a page access token)
APP_TOKEN=$(curl -s -X GET "https://graph.facebook.com/oauth/access_token?client_id=${META_APP_ID}&client_secret=${META_APP_SECRET}&grant_type=client_credentials" | jq -r .access_token)

# Register the webhook callback URL
curl -X POST "https://graph.facebook.com/v19.0/${WHATSAPP_PHONE_NUMBER_ID}/webhooks" \
  -d "url=${WEBHOOK_URL}" \
  -d "verify_token=${VERIFY_TOKEN}" \
  -d "fields=messages,message_template_quality_updates,account_review_status,customer_information" \
  -d "access_token=${ACCESS_TOKEN}"

# Subscribe the app to the webhook events
curl -X POST "https://graph.facebook.com/v19.0/${WHATSAPP_PHONE_NUMBER_ID}/subscriptions" \
  -d "access_token=${ACCESS_TOKEN}" \
  -d "object=whatsapp_business_account"

echo "Webhook registration request sent. Verify the response for success."
