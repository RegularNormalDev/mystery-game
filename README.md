# mystery-game

The one place to open the whole project. It holds no game code: it links the repositories of the game, and the Docker setup to work on them on any computer.

| Folder | What it is |
|---|---|
| [`prototype/`](https://github.com/RegularNormalDev/engine-game-vibe-pseudocoding) | The game as language-agnostic pseudocode. The source of truth for every rule. |
| [`implementation/mystery-game-js/`](https://github.com/RegularNormalDev/mystery-game-js) | The engine in TypeScript, and the command line client that shows how to use it. |
| [`workstation/`](workstation/README.md) | One Docker sandbox per repository, for AI agents that work over SSH. |

The first two are git submodules: this repository records which commit of each one goes together.

## Start

You need Docker and git.

```sh
git clone https://github.com/RegularNormalDev/mystery-game.git
cd mystery-game/workstation
cp .env.example .env                     # then fill it in
docker compose run --rm bootstrap        # clones the repositories
docker compose up -d --build             # starts the sandboxes
```

Do not clone with `--recurse-submodules`: git would not work inside the sandboxes. [workstation/README.md](workstation/README.md) says why, and how to log in.

## Record a new version

`git status` shows a linked repository as changed when it is at another commit than the one recorded here. That is normal while you work. When its new commit is pushed and worth recording:

```sh
git add prototype
git commit -m "Update prototype to delivery 5"
```

Do not run `git submodule update` here: it takes each repository off its branch.

## Roadmap

`mystery-game-js` holds an engine and a client that grow at different speeds. They are split one step at a time:

1. **Done:** this repository links everything as it is.
2. The prototype gets a `develop` branch, where a delivery is published for the engine to follow.
3. The client moves to `mystery-game-client-demo`.
4. What is left becomes `mystery-engine-game-js`, only the engine.
5. The client-demo gets a core that also runs in a browser.
6. The apps start, one at a time: React web view, WebRTC, Tauri desktop, Capacitor mobile. They build on the released client-demo.
