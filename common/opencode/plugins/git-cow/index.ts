import { execFile, spawnSync } from "node:child_process";
import { basename } from "node:path";
import { promisify } from "node:util";
import { Plugin, Worktree } from "@opencode/plugin";

const run = promisify(execFile);
const id = "git-cow";

export default Plugin.define({
  id,
  async setup(ctx) {
    const git = spawnSync("git", ["rev-parse", "--git-dir"], {
      cwd: ctx.location.project.canonical, stdio: "ignore",
    });
    if (git.status !== 0) return;
    // git-cow prints its help and exits with status 2, even when installed.
    if (spawnSync("git-cow", ["--help"], { stdio: "ignore" }).error) return;

    await ctx.worktree.transform((editor) => {
      editor.add({
        id,
        async create({ sourceDirectory, directory, branch }, { signal }) {
          const options = { cwd: sourceDirectory, signal };
          const { stdout } = await run("git", [
            "rev-parse", "--verify", "--end-of-options", `${branch ?? "HEAD"}^{commit}`,
          ], options);
          await run("git-cow", [
            "add", "-b", basename(directory), directory, stdout.trim(),
          ], options);
          return { directory };
        },
        async list(sourceDirectory, { signal }) {
          // git-cow worktrees are ordinary Git worktrees. Use OpenCode's
          // recorded ownership to avoid adopting unrelated checkouts.
          const saved = await ctx.worktree.list({ projectID: ctx.location.project.id });
          const { stdout } = await run("git", ["worktree", "list", "--porcelain", "-z"], {
            cwd: sourceDirectory, signal,
          });
          const fields = new Set(stdout.split("\0"));
          return saved
            .filter((entry) => entry.strategy === id && fields.has(`worktree ${entry.directory}`))
            .map(({ directory }) => ({ directory, type: "worktree" as const }));
        },
        async remove({ directory, force }, { signal }) {
          try {
            await run("git-cow", ["remove", ...(force ? ["--force"] : []), directory], {
              cwd: ctx.location.project.canonical, signal, env: { ...process.env, LC_ALL: "C" },
            });
          } catch (error) {
            if (!force && error instanceof Error && /contains modified or untracked files/.test(error.message)) {
              throw new Worktree.OperationError({ message: error.message, forceRequired: true });
            }
            throw error;
          }
        },
      });
    });
  },
});
