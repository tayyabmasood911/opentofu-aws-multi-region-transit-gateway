#!/usr/bin/env bash
set -euo pipefail

# Verify AWS Multi-Region Transit Gateway peering attachment and static routes.
# Usage:
#   ./scripts/verify_tgw_peering.sh <peering-attachment-id> [primary-region] [secondary-region]
#
# Requires: aws CLI with ec2:DescribeTransitGateway* read permissions and jq.

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <peering-attachment-id> [primary-region] [secondary-region]" >&2
  exit 1
fi

PEERING_ID="$1"
PRIMARY_REGION="${2:-us-east-1}"
SECONDARY_REGION="${3:-us-west-2}"

for cmd in aws jq; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "ERROR: Required command '$cmd' not found in PATH." >&2
    exit 1
  fi
done

echo "Checking peering attachment ${PEERING_ID} in ${PRIMARY_REGION}..."
PRIMARY_STATE=$(aws ec2 describe-transit-gateway-peering-attachments \
  --region "$PRIMARY_REGION" \
  --transit-gateway-attachment-ids "$PEERING_ID" \
  --query 'TransitGatewayPeeringAttachments[0].State' \
  --output text)

echo "Primary peering state: ${PRIMARY_STATE}"
if [[ "$PRIMARY_STATE" != "available" ]]; then
  echo "FAIL: Expected peering attachment state 'available' in ${PRIMARY_REGION}, got '${PRIMARY_STATE}'." >&2
  exit 1
fi

echo "Checking peering attachment ${PEERING_ID} in ${SECONDARY_REGION}..."
SECONDARY_STATE=$(aws ec2 describe-transit-gateway-peering-attachments \
  --region "$SECONDARY_REGION" \
  --transit-gateway-attachment-ids "$PEERING_ID" \
  --query 'TransitGatewayPeeringAttachments[0].State' \
  --output text)

echo "Secondary peering state: ${SECONDARY_STATE}"
if [[ "$SECONDARY_STATE" != "available" ]]; then
  echo "FAIL: Expected peering attachment state 'available' in ${SECONDARY_REGION}, got '${SECONDARY_STATE}'." >&2
  exit 1
fi

for REGION in "$PRIMARY_REGION" "$SECONDARY_REGION"; do
  echo "Inspecting TGW route tables pointing to ${PEERING_ID} in ${REGION}..."
  ROUTE_TABLES=$(aws ec2 describe-transit-gateway-route-tables \
    --region "$REGION" \
    --query 'TransitGatewayRouteTables[].TransitGatewayRouteTableId' \
    --output text)

  FOUND=0
  for RTB in $ROUTE_TABLES; do
    MATCH=$(aws ec2 search-transit-gateway-routes \
      --region "$REGION" \
      --transit-gateway-route-table-id "$RTB" \
      --filters "Name=attachment.transit-gateway-attachment-id,Values=${PEERING_ID}" "Name=state,Values=active" \
      --query 'Routes[].DestinationCidrBlock' \
      --output json)
    COUNT=$(echo "$MATCH" | jq 'length')
    if [[ "$COUNT" -gt 0 ]]; then
      echo "  [OK] Route table ${RTB} has active routes via ${PEERING_ID}: ${MATCH}"
      FOUND=1
    fi
  done

  if [[ "$FOUND" -eq 0 ]]; then
    echo "FAIL: No active routes via ${PEERING_ID} found in ${REGION}." >&2
    exit 1
  fi
done

echo "PASS: TGW peering attachment ${PEERING_ID} is available with active cross-region routes in both regions."
