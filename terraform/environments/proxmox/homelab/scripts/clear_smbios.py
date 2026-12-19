#!/usr/bin/env python3

import json
import os
import ssl
import sys
import urllib.error
import urllib.parse
import urllib.request
import uuid


def api_request(url, token, insecure, method="GET", data=None):
    headers = {
        "Authorization": f"PVEAPIToken={token}",
    }
    if data is not None:
        headers["Content-Type"] = "application/x-www-form-urlencoded"

    request = urllib.request.Request(
        url,
        data=data,
        headers=headers,
        method=method,
    )
    context = ssl._create_unverified_context() if insecure else None

    return urllib.request.urlopen(request, context=context, timeout=30)


def main():
    query = json.load(sys.stdin)
    endpoint = query["endpoint"].rstrip("/")
    insecure = query["insecure"].lower() == "true"
    vms = json.loads(query["vms"])
    token = query.get("api_token") or os.environ.get("PROXMOX_VE_API_TOKEN")
    existing_vms = {}

    if not token:
        raise RuntimeError(
            "proxmox_api_token or PROXMOX_VE_API_TOKEN is not set"
        )

    for vm in vms:
        node_name = urllib.parse.quote(vm["node_name"], safe="")
        vm_id = vm["vm_id"]
        vm_name = vm["name"]
        config_url = f"{endpoint}/api2/json/nodes/{node_name}/qemu/{vm_id}/config"

        try:
            api_request(config_url, token, insecure)
        except urllib.error.HTTPError as error:
            body = error.read().decode("utf-8", errors="replace")
            if error.code == 404 or "does not exist" in body.lower():
                continue
            raise RuntimeError(
                f"failed to read VM {vm_id} on node {vm['node_name']}: "
                f"HTTP {error.code}: {body}"
            ) from error

        existing_vms[vm_name] = f"{vm['node_name']}/{vm_id}"

        stable_uuid = uuid.uuid5(
            uuid.NAMESPACE_DNS,
            f"terraform-proxmox-smbios:{vm['node_name']}:{vm_id}",
        )
        payload = urllib.parse.urlencode(
            {
                "smbios1": f"base64=1,uuid={stable_uuid}",
            }
        ).encode("ascii")

        try:
            api_request(config_url, token, insecure, method="PUT", data=payload)
        except urllib.error.HTTPError as error:
            body = error.read().decode("utf-8", errors="replace")
            raise RuntimeError(
                f"failed to clear SMBIOS for VM {vm_id} on node "
                f"{vm['node_name']}: HTTP {error.code}: {body}"
            ) from error

    print(
        json.dumps(
            {
                "status": "cleared",
                "existing_vms": json.dumps(existing_vms),
            }
        )
    )


try:
    main()
except Exception as error:
    print(str(error), file=sys.stderr)
    sys.exit(1)
