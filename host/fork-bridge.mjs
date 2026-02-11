#!/usr/bin/env node
import http from "node:http";
import { spawn } from "node:child_process";

const port = Number(process.env.FORK_BRIDGE_PORT || 46666);
const token = process.env.FORK_BRIDGE_TOKEN || "";

function sendJson(res, status, payload) {
  res.writeHead(status, { "content-type": "application/json" });
  res.end(JSON.stringify(payload));
}

function openInFork(path) {
  return new Promise((resolve, reject) => {
    const child = spawn("fork", [], {
      cwd: path,
      stdio: "ignore",
    });
    child.on("error", reject);
    child.on("exit", (code) => {
      if (code === 0) {
        resolve();
        return;
      }
      reject(new Error(`open exited with code ${code}`));
    });
  });
}

const server = http.createServer(async (req, res) => {
  if (req.method !== "POST" || req.url !== "/open") {
    sendJson(res, 404, { ok: false, error: "not_found" });
    return;
  }

  if (token && req.headers["x-fork-token"] !== token) {
    sendJson(res, 401, { ok: false, error: "unauthorized" });
    return;
  }

  const chunks = [];
  req.on("data", (chunk) => chunks.push(chunk));

  req.on("end", async () => {
    try {
      const body = JSON.parse(Buffer.concat(chunks).toString("utf8") || "{}");
      if (!body.path || typeof body.path !== "string") {
        sendJson(res, 400, { ok: false, error: "path_required" });
        return;
      }

      await openInFork(body.path);
      sendJson(res, 200, { ok: true });
    } catch (error) {
      sendJson(res, 500, {
        ok: false,
        error: "open_failed",
        detail: String(error?.message || error),
      });
    }
  });
});

server.listen(port, "127.0.0.1", () => {
  console.log(`fork-bridge listening on http://127.0.0.1:${port}`);
});
