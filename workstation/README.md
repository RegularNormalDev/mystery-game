# Workstation

One sandbox (a Docker container) per repository. An AI agent inside sees only that repository. The logins are shared, so you log in once.

| Sandbox | Repository | SSH |
|---|---|---|
| `prototype` | `/workspace/prototype` | `dev@127.0.0.1`, port 2221 |
| `mystery-game-engine-js` | `/workspace/mystery-game-engine-js` | `dev@127.0.0.1`, port 2222 |
| `mystery-game-client-demo-js` | `/workspace/mystery-game-client-demo-js` | `dev@127.0.0.1`, port 2223 |
| `mystery-game-react-web-view` | `/workspace/mystery-game-react-web-view` | `dev@127.0.0.1`, port 2224 |
| `mystery-game-design` | `/workspace/mystery-game-design` | `dev@127.0.0.1`, port 2225 |

Run every `docker compose` command below in this folder.

## First time

1. Copy `.env.example` to `.env` and fill in the two paths.
2. `docker compose run --rm bootstrap` clones the repositories. It skips those already there.
3. `docker compose up -d --build` starts the sandboxes.
4. Log in once, in any sandbox. The others use the same logins, also after a rebuild:

   ```sh
   ssh -p 2222 dev@127.0.0.1
   claude          # then /login
   agy login       # the reviewer of npm run review
   gh auth login   # paste a token, see below
   ```

5. Install the packages of the two implementations, each in its own sandbox:

   ```sh
   cd /workspace/mystery-game-engine-js && npm ci         # port 2222
   cd /workspace/mystery-game-client-demo-js && npm ci    # port 2223
   ```

### GitHub token

Make one [fine-grained token](https://github.com/settings/personal-access-tokens/new) for all sandboxes:

- Repository access: only the repositories of the game, never "All repositories". Add each new one when it exists.
- Permissions: Contents and Pull requests, read and write. Add Workflows if an agent may change GitHub Actions.

In `gh auth login`, choose GitHub.com, HTTPS, and "Paste an authentication token".

## Browser terminal of the client

The client's web server accepts connections only from its own machine, here the sandbox. Forward its port over SSH, in Orca or like this, then open http://localhost:4173:

```sh
ssh -t -L 4173:127.0.0.1:4173 -p 2223 dev@127.0.0.1 "cd /workspace/mystery-game-client-demo-js && npm run web"
```

## Orca

Add each sandbox as an SSH host: host `127.0.0.1`, its port, user `dev`, and your private key. Then add its folder in `/workspace` as a project of that host, not the folder on your computer.

Start every worktree from `develop`: Orca may propose `main`, the default branch on GitHub. A new worktree of an implementation starts without its submodules and packages, and Orca prepares it with the commands of its `orca.yaml`. Orca may ask you to approve them the first time. You can also run them by hand.

## Good to know

- **Full clones, not submodule checkouts.** In a submodule checkout `.git` is a file that points to the parent repository. A sandbox does not mount the parent, so git would fail inside it.
- **What an agent can reach:** the files of its repository, the shared logins, and the internet. Not your other repositories, and not the `.claude` folder of your computer.
- **What sharing the logins costs:** the GitHub token works in every sandbox, so an agent can push to any repository the token covers. Claude's settings and history are shared too. In every repository with a sandbox, GitHub accepts changes to `main` and `develop` only through a pull request. Protect them in every new repository too.
- **The only open ports are SSH**, and they listen on this computer only.
- **SSH says the host key changed?** Another container used that port before. Run `ssh-keygen -R "[127.0.0.1]:2222"` once, with the port in question.
- **Update Claude Code:** change `CLAUDE_CODE_VERSION` in the `Dockerfile` and rebuild.
- **What a rebuild keeps:** the repositories, the logins, Orca's worktrees (`~/orca`) and Orca's memory (`~/.orca`: its projects and terminal history). Anything else inside a sandbox is erased, and open terminals close.
- **Make worktrees with Orca**, which puts them in `~/orca/workspaces`. `/workspace` itself is read-only for agents; only the repository inside it can change. On Windows, commit and push from a worktree too: `/workspace` is on the disk of Windows, where the browser tests take about four times as long and can time out.
- **Orca keeps reconnecting after a rebuild?** Disconnect the host in Orca and connect it again, so that Orca installs its server in the new container.
- **`docker compose down -v` deletes the logins, the worktrees made by Orca and Orca's memory.** Without `-v` they stay.
