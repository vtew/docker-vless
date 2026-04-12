#!/bin/sh

set -e

echo UUID: ${UUID:=$(sing-box generate uuid)}

cat <<EOF > config.json
{
  "inbounds": [
    {
      "type": "vless",
      "listen": "::",
      "listen_port": ${PORT:-8080},
      "users": [
        {
          "uuid": "$UUID"
        }
      ],
      "transport": {
        "type": "ws",
        "max_early_data": 2560,
        "early_data_header_name": "Sec-WebSocket-Protocol"
      }
    }
  ]
}
EOF

trap 'kill 0' EXIT

sing-box run 2>/dev/null &

if [[ $TOKEN ]]; then
  cloudflared tunnel run --token $TOKEN 2>/dev/null &
else
  cloudflared tunnel --url http://[::]:8080 2> cloudflared.log &
  echo SNI: $(tail -f cloudflared.log | grep -m 1 -o '[a-z-]*\.trycloudflare.com')
fi

wait -n
