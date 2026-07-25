# pointa-connect

Minimal portable scripts for connecting to the Point A VM through the currently published Cloudflare Access endpoint on Rentry.

## Files

- `scripts/pointa-connect.sh` - resolves the `*.trycloudflare.com` hostname, starts a local Cloudflared SSH proxy on `localhost:2222`, then runs `ssh`.
- `scripts/pointa-status.sh` - resolves the endpoint, starts the proxy, and runs a noninteractive status check.
- `config.example.env` - optional environment overrides.

## Prerequisites

- `/tmp/cloudflared` must exist and be executable, or set `POINTA_CLOUDFLARED`.
- A local SSH config containing the host alias, default `pointa-local`.
- Valid SSH credentials/keys already installed locally. This package intentionally includes no credentials or private keys.
- Standard shell tools: `bash`, `ssh`, `sed`, `grep`, `head`, and either `curl` or `wget`.

Example SSH config entry (adjust user/key as appropriate):

```sshconfig
Host pointa-local
  HostName localhost
  Port 2222
  User YOUR_USER
  IdentityFile ~/.ssh/YOUR_PRIVATE_KEY
  StrictHostKeyChecking accept-new
```

## Usage

Optionally copy and edit the example environment file:

```sh
cp config.example.env config.env
. ./config.env
```

Interactive SSH session:

```sh
./scripts/pointa-connect.sh
```

Run a command:

```sh
./scripts/pointa-connect.sh 'hostname && uptime'
```

Check service status:

```sh
./scripts/pointa-status.sh
```

The scripts fetch `https://rentry.co/pointa-re-88b1756c7cc50cf8`, robustly extract the first `*.trycloudflare.com` hostname, run:

```sh
/tmp/cloudflared access ssh --hostname HOST --url localhost:2222
```

and cleanly terminate that proxy when SSH exits.

## Security notes

- Do not commit private keys, passwords, tokens, or populated credential files.
- Treat the Rentry page as a discovery channel only; SSH host key checking and your SSH keys remain the trust boundary.
- Review `~/.ssh/config` permissions and use least-privilege keys for this VM.
- The Cloudflared proxy listens only on the configured local URL (`localhost:2222` by default).
