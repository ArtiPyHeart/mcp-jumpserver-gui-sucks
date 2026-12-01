#!/bin/bash
set +x
set -euo pipefail

force_login=0
while [[ $# -gt 0 ]]; do
    case "$1" in
        -f|--force)
            force_login=1
            shift
            ;;
        -h|--help)
            cat <<'EOF'
Usage: login.sh [--force|-f]

Refresh the persisted JumpServer terminal web session, falling back to a fresh
login only when authentication is missing or expired.

Options:
  -f, --force   Skip session refresh and force a fresh interactive login
                (still reuses an existing valid durable access key).
  -h, --help    Show this help message.
EOF
            exit 0
            ;;
        *)
            echo "Usage: $0 [--force|-f]" >&2
            exit 2
            ;;
    esac
done

# Keep this local copy private: it contains a plaintext login password.
unset JUMPSERVER_PASSWORD
JUMPSERVER_URL='https://jumpserver.example.com'
JUMPSERVER_USERNAME='alice'
JUMPSERVER_PASSWORD='replace-with-your-password'

if [[ "$force_login" -eq 0 ]]; then
    if uvx mcp-jumpserver-gui-sucks@0.4.2 refresh-session --force; then
        exit 0
    else
        refresh_status=$?
    fi

    # Only missing or invalid authentication should start a new login.
    if [[ "$refresh_status" -ne 3 ]]; then
        exit "$refresh_status"
    fi
fi

printf '%s\n' "$JUMPSERVER_PASSWORD" |
    uvx mcp-jumpserver-gui-sucks@0.4.2 login \
        --base-url "$JUMPSERVER_URL" \
        --username "$JUMPSERVER_USERNAME" \
        --password-stdin
