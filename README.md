# Infra

My [NixOS](https://nixos.org/) infra managed with [Colmena](https://github.com/zhaofengli/colmena)

Notes: I have no fucking idea of what I'm doing. Use it at your own risk.

![infra](infra.svg)

## Usage

Update the inputs:

```shell
$ nix flake update
```

Enter in the development environment:

```shell
$ nix develop --command fish
```

Run the checks:

```shell
$ nix flake check
```

Deploy the config

```shell
$ deploy
```

## Sops

### Where the fuck did I backup my private key?

In your password manager, "Sops (age)" entry.

### Where the fuck should I put my key?

In `~/.config/sops/age/keys.txt`.

Format of the file:

```
# public key: <public key>
<private key>
```

E.g:

```
# public key: age123456...
AGE-SECRET-KEY-123456...
```

### Generate server key

Generate the key with:
```shell
$ age-keygen -pq 
```

Put the private key on the server:

```shell
# mkdir -p /var/lib/sops
# nvim /var/lib/sops/keys.txt
# chmod 600 /var/lib/sops/keys.txt
```

Add the public key in `.sops.yaml` and update all your secrets files

```
$ nvim .sops.yaml
$ sops updatekeys secrets/*.yaml machines/*/secrets/*.yaml
```


### Generate server public key

Get the public key:

```shell
$ ssh root@hiraeth.jtremesay.eu cat /etc/ssh/ssh_host_ed25519_key.pub | ssh-to-age
```

Add it to `.sops.yaml` then recrypt `secrets/default.yaml`:

```shell
$ sops updatekeys secrets/default.yaml
```

### Update secrets file:

```shell
$ sops edit secrets/default.yaml
```

## Tailscale

```shell
tailscale up --login-server https://headscale.jtremesay.eu
```

## Borgmatic

### Where the fuck did I backup the password?

In your password manager, "Borg backup (storage box)" entry.

## Reference

- [NixOS Options](https://nixos.org/manual/nixos/stable/options)
- [NixOS Search](https://search.nixos.org/options)
- [Home Manager](https://nix-community.github.io/home-manager/options.xhtml)
- [Colmena](https://colmena.cli.rs/unstable/)