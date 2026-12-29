# Workstation

One sandbox (a Docker container) per repository. An AI agent inside sees only that repository, and has its own logins.

| Sandbox | Repository | SSH |
|---|---|---|
| `prototype` | `/workspace/prototype` | `dev@127.0.0.1`, port 2221 |
| `mystery-game-js` | `/workspace/mystery-game-js` | `dev@127.0.0.1`, port 2222 |

Run every `docker compose` command below in this folder.

## First time

1. Copy `.env.example` to `.env` and fill in the two paths.
2. `docker compose run --rm bootstrap` clones the repositories. It skips those already there.
3. `docker compose up -d --build` starts the sandboxes.
4. Log in inside each one. The logins stay after a rebuild:

   ```sh
   ssh -p 2222 dev@127.0.0.1
   claude          # then /login
   agy login       # the reviewer, only where you run npm run review
   gh auth login   # paste a token, see below
   ```

5. In `mystery-game-js`, install the packages:

   ```sh
   cd /workspace/mystery-game-js
   npm ci && npm ci --prefix engine && npm ci --prefix client
   ```

### GitHub token

Make one [fine-grained token](https://github.com/settings/personal-access-tokens/new) per sandbox, so an agent can change only its own repository:

- Repository access: only the repository of that sandbox.
- Permissions: Contents and Pull requests, read and write. Add Workflows if the agent may change GitHub Actions.

In `gh auth login`, choose GitHub.com, HTTPS, and "Paste an authentication token".

## Browser terminal of the client

The client's web server accepts connections only from its own machine, here the sandbox. Forward its port over SSH, in Orca or like this, then open http://localhost:4173:

```sh
ssh -t -L 4173:127.0.0.1:4173 -p 2222 dev@127.0.0.1 "cd /workspace/mystery-game-js/client && npm run web"
```

## Orca

Add each sandbox as an SSH host: host `127.0.0.1`, its port, user `dev`, and your private key. Then open its folder in `/workspace`.

A new worktree starts with an empty `prototype/` and no packages. In a worktree of `mystery-game-js`, run this first:

```sh
git submodule update --init
npm ci && npm ci --prefix engine && npm ci --prefix client
```

## Good to know

- **Full clones, not submodule checkouts.** In a submodule checkout `.git` is a file that points to the parent repository. A sandbox does not mount the parent, so git would fail inside it.
- **What an agent can reach:** its repository, its own logins, and the internet. Not your other repositories, and not the `.claude` folder of your computer.
- **The only open ports are SSH**, and they listen on this computer only.
- **SSH says the host key changed?** Another container used that port before. Run `ssh-keygen -R "[127.0.0.1]:2222"` once, with the port in question.
- **Update Claude Code:** change `CLAUDE_CODE_VERSION` in the `Dockerfile` and rebuild.
- **`docker compose down -v` deletes the logins and the worktrees made by Orca.** Without `-v` they stay.
