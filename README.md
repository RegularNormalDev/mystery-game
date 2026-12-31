# mystery-game

The one place to open the whole project. It holds no game code: it links the repositories of the game, and the Docker setup to work on them on any computer.

| Folder | What it is |
|---|---|
| [`prototype/`](https://github.com/RegularNormalDev/mystery-game-prototype) | The game as language-agnostic pseudocode. The source of truth for every rule. |
| [`design/`](https://github.com/RegularNormalDev/mystery-game-design) | How the game looks, for any app and any framework: the source of truth for every screen. |
| [`implementation/mystery-game-engine-js/`](https://github.com/RegularNormalDev/mystery-game-engine-js) | The engine in TypeScript: every rule of the prototype, and no user interface. |
| [`implementation/mystery-game-client-demo-js/`](https://github.com/RegularNormalDev/mystery-game-client-demo-js) | A command line client and browser terminal, and the core that apps build on: the demo of how to use the engine. |
| [`implementation/mystery-game-react-web-view/`](https://github.com/RegularNormalDev/mystery-game-react-web-view) | The first app, in beta: the game as React web views, on the released client-demo. |
| [`workstation/`](workstation/README.md) | One Docker sandbox per repository, for AI agents that work over SSH. |

All but the last are git submodules: this repository records which commit of each one goes together.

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

## How a delivery moves

Each repository works on `develop` and releases to `main`.

1. The prototype publishes a delivery on its `develop`.
2. `mystery-game-engine-js` records that exact commit and implements it.
3. If a rule turns out to be missing, ambiguous or contradictory, the agent stops and opens an issue with the label `loophole` in the prototype. You decide, the prototype gets one more interaction, and the implementation moves to it.
4. `mystery-game-client-demo-js` moves its engine link to the finished engine, and plays the delivery. If the engine has a problem, the agent opens an issue in `mystery-game-engine-js`, and never works around it in the client.
5. When the client plays the delivery with success, everything is released to `main`, in this order: the recorded prototype commit, the engine, the client.

So the prototype can already work on the next delivery while the engine finishes this one. The `CLAUDE.md` of each repository has the details.

The design moves on its own: a screen is drawn and approved in `design/`, released to its `main`, and then built by the apps.

## Record a new version

`git status` shows a linked repository as changed when it is at another commit than the one recorded here. That is normal while you work. When its new commit is pushed and worth recording:

```sh
git add prototype
git commit -m "Update prototype to delivery 5"
```

Do not run `git submodule update` here: it takes each repository off its branch.

## Roadmap

The engine and the client grow at different speeds, and started in one repository. They are split one step at a time:

1. **Done:** this repository links everything as it is.
2. **Done:** the prototype has a `develop` branch, where a delivery is published for the engine to follow. `mystery-game-engine-js` v0.0.4 is the last release with the engine and the client together.
3. **Done:** the client moved, with its history, to `mystery-game-client-demo-js`, which links the engine.
4. **Done:** the repositories have their final names. `mystery-game-engine-js` has the engine at its root, and the client has its first release. A second release of the same delivery gets a number after it, such as `v0.0.4-2`.
5. **Done:** the client-demo has a core that plays a game without printing anything, in Node and in a browser. Its release `v0.0.4-2` has a [guide for apps](https://github.com/RegularNormalDev/mystery-game-client-demo-js/blob/v0.0.4-2/docs/core.md).
6. **Now:** the apps start, one at a time: React web view, WebRTC, Tauri desktop, Capacitor mobile. They build on the released client-demo. The React web view has its repository and its sandbox, and no app yet. Its screens come from `design/`, starting with the match.
