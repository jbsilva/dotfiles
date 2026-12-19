# secrets

Encrypted with [sops] and an [age] key, decrypted at activation by [sops-nix].

This repository is public. Everything here is safe to commit **because it is encrypted**, not
because it is harmless. `secrets.yaml` is the only file, and sops encrypts its values and leaves its
keys readable, so a diff still shows which secret changed.

The wiring is in [`nix-darwin/modules/secrets.nix`](../nix-darwin/modules/secrets.nix), and which
key a file is encrypted to is in [`.sops.yaml`](../.sops.yaml).

## First-time setup

Run these once, on the MacBook. Nothing works until the key exists.

1. Make the key pair. Keep the private half out of this repo.

   ```sh
   mkdir -p ~/Library/Application\ Support/sops/age
   age-keygen -o ~/Library/Application\ Support/sops/age/keys.txt
   ```

   sops-nix reads the key from this path. When `$XDG_CONFIG_HOME` is set, the `sops` command looks
   for the key there instead. So `.zshrc` sets `SOPS_AGE_KEY_FILE` to this path.

   The key must be post-quantum: the public key starts with `age1pq1` and the private key with
   `AGE-SECRET-KEY-PQ-`. age 1.4 and later make this kind by default. age 1.3 makes it only with
   `age-keygen -pq`, and without the flag it makes a classic X25519 key with no warning. Older
   versions cannot make one. See "One classic key is enough to break the file" below.

2. Put the `age1pq1...` public key it prints in `keys:` in `.sops.yaml`. It is about 2,000
   characters long.

3. Back the private key up somewhere that is not this repository, and is not the same disk. It is
   the only thing that can read any of this.

4. Create the file and put the first secret in it:

   ```sh
   sops secrets/secrets.yaml
   ```

   `sops` opens `$EDITOR` on the decrypted text and encrypts what you save. Give it this shape:

   ```yaml
   ssh_config: |
     Host nas
       HostName ...
   ```

   The `|` matters: it makes the whole SSH config one string value, so sops encrypts it as one blob
   and the file lands byte for byte.

5. `just switch`. sops-nix writes `~/.ssh/config`, mode 600.

## Moving ~/.ssh/config in

The file already on disk is the source. This reads it into the right key without it ever passing
through a shell history:

```sh
# From the repo root, with .sops.yaml filled in.
{ printf 'ssh_config: |\n'; sed 's/^/  /' ~/.ssh/config; } |
  sops encrypt --filename-override secrets/secrets.yaml /dev/stdin > secrets/secrets.yaml
```

sops matches the `path_regex` in `.sops.yaml` against the input file name, and the redirect does not
count. `--filename-override` gives it the name that matches. If sops fails, the shell has already
created an empty `secrets/secrets.yaml`, so delete it before you try again.

Then check it round-trips **before** letting activation overwrite the original:

```sh
sops --decrypt secrets/secrets.yaml | yq -r .ssh_config | diff - ~/.ssh/config \
  && echo "identical"
```

`just switch` replaces `~/.ssh/config` with a link to the decrypted copy under `/run`.
home-manager's `backupFileExtension` does not apply to sops-nix, so move the original aside yourself
first if you want a copy:

```sh
cp ~/.ssh/config ~/.ssh/config.pre-sops
```

## Adding a secret

1. `sops secrets/secrets.yaml`, add a key.
2. Add a matching entry to `sops.secrets` in `nix-darwin/modules/secrets.nix`, with the `path`,
   `owner` and `mode` the consumer needs.
3. `just switch`.

## Adding a machine

Each machine gets its own key pair, never a copy of this one.

1. `age-keygen` on that machine, as in step 1 above. Make sure that the public key starts with
   `age1pq1` before you add it.
2. Add its public key to `keys:` and to the `key_groups` list in `.sops.yaml`.
3. `sops updatekeys secrets/secrets.yaml`, which re-encrypts to every recipient listed. Without this
   step the new machine cannot read the existing values.

## Traps

**One classic key is enough to break the file.** This repository is public, so anyone can store
`secrets.yaml` today and attack it later. sops encrypts the values with AES-256, which a quantum
computer does not break. It then encrypts that AES key once for each recipient in `.sops.yaml`. A
quantum computer can break a classic X25519 recipient. It cannot break a post-quantum one, which
combines ML-KEM-768 with X25519. Any one recipient unlocks every value, so every key in `keys:` must
start with `age1pq1`.

**A new key does not protect old commits.** Git keeps every earlier version of `secrets.yaml`, each
encrypted to the keys of its time. If an old version of a secret is public, change that secret.

**Removing a key takes two commands, in this order.** After you delete a key from `.sops.yaml`, run
`sops updatekeys secrets/secrets.yaml` and then `sops rotate -i secrets/secrets.yaml`. `rotate`
makes a new AES key but sends it to the recipients already in `secrets.yaml`, not to the ones in
`.sops.yaml`. If you run it first, the removed key can read the new AES key too.

**gitleaks does not know post-quantum private keys.** Its built-in age rule matches only
`AGE-SECRET-KEY-1`. `.gitleaks.toml` adds a rule for `AGE-SECRET-KEY-PQ-1`.

**Editing `.sops.yaml` does not re-encrypt anything.** It only decides what a *future* encryption
does. Run `sops updatekeys` after every change to `keys:`.

**Do not `git add` a decrypted file.** There is no plaintext file to add if the flow above is
followed: `sops` never writes one. `just scan` runs gitleaks over the whole history and is the
backstop.

**The age key is not the GPG key.** The GPG key on the YubiKey signs commits. Decryption at
activation has to be unattended, and a YubiKey touch is not.

[age]: https://github.com/FiloSottile/age
[sops]: https://github.com/getsops/sops
[sops-nix]: https://github.com/Mic92/sops-nix
