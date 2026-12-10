unit WebAssets;

{$mode objfpc}{$H+}

interface

uses
  mormot.core.base;

function GetIndexHtml: RawUtf8;

implementation

function GetIndexHtml: RawUtf8;
begin
  Result :=
    '<!doctype html>'#10 +
    '<html lang="en">'#10 +
    '<head>'#10 +
    '  <meta charset="utf-8">'#10 +
    '  <meta name="viewport" content="width=device-width,initial-scale=1">'#10 +
    '  <title>Nikrun Kanban - mORMot 2 Mini Web App</title>'#10 +
    '  <style>'#10 +
    '    :root{color-scheme:light dark;--bg:#f6f7fb;--card:#ffffff;--border:#dfe3ec;'#10 +
    '      --text:#171c26;--muted:#5b6476;--accent:#2563eb;--accent-fg:#ffffff;'#10 +
    '      --col:#eef1f7;--badge:#e0e7ff;--badge-fg:#1e40af;--danger:#dc2626}'#10 +
    '    @media(prefers-color-scheme:dark){:root{--bg:#0f131a;--card:#181e29;--border:#293244;'#10 +
    '      --text:#e6ebf5;--muted:#93a0b8;--accent:#3b82f6;--accent-fg:#ffffff;'#10 +
    '      --col:#131822;--badge:#1e293b;--badge-fg:#93c5fd;--danger:#ef4444}}'#10 +
    '    *{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,sans-serif;'#10 +
    '      background:var(--bg);color:var(--text);line-height:1.45}'#10 +
    '    .wrap{max-width:1080px;margin:0 auto;padding:1.5rem 1.25rem 2.5rem}'#10 +
    '    header{display:flex;flex-wrap:wrap;gap:1rem;align-items:center;'#10 +
    '      justify-content:space-between;margin-bottom:1.25rem}'#10 +
    '    h1{margin:0;font-size:1.35rem;letter-spacing:-.01em}'#10 +
    '    .meta{font-size:.85rem;color:var(--muted);background:var(--card);'#10 +
    '      border:1px solid var(--border);padding:.35rem .7rem;border-radius:999px}'#10 +
    '    form.add{display:flex;flex-wrap:wrap;gap:.6rem;background:var(--card);'#10 +
    '      border:1px solid var(--border);padding:.85rem;border-radius:10px;margin-bottom:1.25rem}'#10 +
    '    input,select,button{font:inherit;border-radius:7px;border:1px solid var(--border);'#10 +
    '      padding:.5rem .7rem;background:var(--bg);color:var(--text)}'#10 +
    '    input[name="title"]{flex:2 1 220px}input[name="tag"]{flex:1 1 110px}'#10 +
    '    button{cursor:pointer;background:var(--card)}button.primary{background:var(--accent);'#10 +
    '      color:var(--accent-fg);border-color:var(--accent);font-weight:600}'#10 +
    '    button.ghost{color:var(--muted)}button.danger{color:var(--danger)}'#10 +
    '    .board{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:1rem}'#10 +
    '    @media(max-width:780px){.board{grid-template-columns:1fr}}'#10 +
    '    .col{background:var(--col);border:1px solid var(--border);border-radius:10px;padding:.85rem}'#10 +
    '    .col-head{display:flex;justify-content:space-between;align-items:center;'#10 +
    '      margin-bottom:.75rem;font-weight:600;font-size:.95rem}'#10 +
    '    .count{font-size:.8rem;color:var(--muted);background:var(--card);'#10 +
    '      border:1px solid var(--border);border-radius:999px;padding:.1rem .55rem}'#10 +
    '    .cards{display:flex;flex-direction:column;gap:.65rem;min-height:4rem}'#10 +
    '    .card{background:var(--card);border:1px solid var(--border);border-radius:8px;padding:.75rem}'#10 +
    '    .card-top{display:flex;justify-content:space-between;gap:.5rem;align-items:flex-start}'#10 +
    '    .card-title{font-weight:600;word-break:break-word}'#10 +
    '    .tag{display:inline-block;font-size:.75rem;background:var(--badge);color:var(--badge-fg);'#10 +
    '      padding:.1rem .5rem;border-radius:999px;margin-top:.4rem}'#10 +
    '    .actions{display:flex;gap:.4rem;margin-top:.65rem;flex-wrap:wrap}'#10 +
    '    .actions button{padding:.25rem .55rem;font-size:.8rem}'#10 +
    '    .status{margin-top:.75rem;font-size:.85rem;color:var(--muted);min-height:1.2em}'#10 +
    '  </style>'#10 +
    '</head>'#10 +
    '<body>'#10 +
    '  <div class="wrap">'#10 +
    '    <header>'#10 +
    '      <h1>Nikrun Kanban &middot; mORMot 2</h1>'#10 +
    '      <div id="server-meta" class="meta">Connecting to mORMot 2...</div>'#10 +
    '    </header>'#10 +
    '    <form id="add-form" class="add">'#10 +
    '      <input name="title" type="text" placeholder="New task title..." required maxlength="120">'#10 +
    '      <input name="tag" type="text" placeholder="Tag (e.g. api)" value="pascal" maxlength="32">'#10 +
    '      <select name="column">'#10 +
    '        <option value="todo">To Do</option>'#10 +
    '        <option value="doing">In Progress</option>'#10 +
    '        <option value="done">Done</option>'#10 +
    '      </select>'#10 +
    '      <button type="submit" class="primary">Add Card</button>'#10 +
    '      <button type="button" id="reset-btn" class="ghost">Reset Demo</button>'#10 +
    '    </form>'#10 +
    '    <section class="board" id="board">'#10 +
    '      <div class="col" data-col="todo">'#10 +
    '        <div class="col-head"><span>To Do</span><span class="count" id="count-todo">0</span></div>'#10 +
    '        <div class="cards" id="col-todo"></div>'#10 +
    '      </div>'#10 +
    '      <div class="col" data-col="doing">'#10 +
    '        <div class="col-head"><span>In Progress</span><span class="count" id="count-doing">0</span></div>'#10 +
    '        <div class="cards" id="col-doing"></div>'#10 +
    '      </div>'#10 +
    '      <div class="col" data-col="done">'#10 +
    '        <div class="col-head"><span>Done</span><span class="count" id="count-done">0</span></div>'#10 +
    '        <div class="cards" id="col-done"></div>'#10 +
    '      </div>'#10 +
    '    </section>'#10 +
    '    <div class="status" id="status-msg"></div>'#10 +
    '  </div>'#10 +
    '  <script>'#10 +
    '    const COLS = ["todo", "doing", "done"];'#10 +
    '    const statusEl = document.getElementById("status-msg");'#10 +
    '    function setStatus(msg) { statusEl.textContent = msg || ""; }'#10 +
    '    async function api(path, opts) {'#10 +
    '      const res = await fetch(path, opts);'#10 +
    '      const data = await res.json();'#10 +
    '      if (!res.ok) throw new Error(data.error || ("HTTP " + res.status));'#10 +
    '      return data;'#10 +
    '    }'#10 +
    '    function makeBtn(label, cls, onClick) {'#10 +
    '      const b = document.createElement("button");'#10 +
    '      b.type = "button"; b.textContent = label;'#10 +
    '      if (cls) b.className = cls;'#10 +
    '      b.addEventListener("click", onClick);'#10 +
    '      return b;'#10 +
    '    }'#10 +
    '    function renderBoard(cards) {'#10 +
    '      for (const c of COLS) {'#10 +
    '        document.getElementById("col-" + c).textContent = "";'#10 +
    '        document.getElementById("count-" + c).textContent = "0";'#10 +
    '      }'#10 +
    '      const counts = { todo: 0, doing: 0, done: 0 };'#10 +
    '      for (const card of cards) {'#10 +
    '        const col = COLS.includes(card.column) ? card.column : "todo";'#10 +
    '        counts[col]++;'#10 +
    '        const el = document.createElement("article"); el.className = "card";'#10 +
    '        const top = document.createElement("div"); top.className = "card-top";'#10 +
    '        const title = document.createElement("div"); title.className = "card-title";'#10 +
    '        title.textContent = card.title;'#10 +
    '        top.appendChild(title); el.appendChild(top);'#10 +
    '        if (card.tag) {'#10 +
    '          const tag = document.createElement("span"); tag.className = "tag";'#10 +
    '          tag.textContent = card.tag; el.appendChild(tag);'#10 +
    '        }'#10 +
    '        const act = document.createElement("div"); act.className = "actions";'#10 +
    '        const idx = COLS.indexOf(col);'#10 +
    '        if (idx > 0) act.appendChild(makeBtn("<-", "", () => moveCard(card.id, COLS[idx - 1])));'#10 +
    '        if (idx < COLS.length - 1) act.appendChild(makeBtn("->", "", () => moveCard(card.id, COLS[idx + 1])));'#10 +
    '        act.appendChild(makeBtn("Delete", "danger", () => deleteCard(card.id)));'#10 +
    '        el.appendChild(act);'#10 +
    '        document.getElementById("col-" + col).appendChild(el);'#10 +
    '      }'#10 +
    '      for (const c of COLS) document.getElementById("count-" + c).textContent = String(counts[c]);'#10 +
    '    }'#10 +
    '    async function loadInfo() {'#10 +
    '      const info = await api("/api/info");'#10 +
    '      document.getElementById("server-meta").textContent ='#10 +
    '        info.service + " " + info.version + " | " + info.target + " | FPC " + info.fpc + " (" + info.profile + ")";'#10 +
    '    }'#10 +
    '    async function refresh() {'#10 +
    '      const cards = await api("/api/cards");'#10 +
    '      renderBoard(cards);'#10 +
    '    }'#10 +
    '    async function moveCard(id, column) {'#10 +
    '      await api("/api/cards/" + id, { method: "PUT",'#10 +
    '        headers: { "Content-Type": "application/json" }, body: JSON.stringify({ column }) });'#10 +
    '      await refresh();'#10 +
    '    }'#10 +
    '    async function deleteCard(id) {'#10 +
    '      await api("/api/cards/" + id, { method: "DELETE" });'#10 +
    '      await refresh();'#10 +
    '    }'#10 +
    '    document.getElementById("add-form").addEventListener("submit", async (e) => {'#10 +
    '      e.preventDefault();'#10 +
    '      const fd = new FormData(e.target);'#10 +
    '      try {'#10 +
    '        await api("/api/cards", { method: "POST", headers: { "Content-Type": "application/json" },'#10 +
    '          body: JSON.stringify({ title: fd.get("title"), tag: fd.get("tag"), column: fd.get("column") }) });'#10 +
    '        e.target.elements.title.value = "";'#10 +
    '        setStatus("");'#10 +
    '        await refresh();'#10 +
    '      } catch (err) { setStatus(err.message); }'#10 +
    '    });'#10 +
    '    document.getElementById("reset-btn").addEventListener("click", async () => {'#10 +
    '      const cards = await api("/api/reset", { method: "POST" });'#10 +
    '      renderBoard(cards); setStatus("Board reset to demo cards.");'#10 +
    '    });'#10 +
    '    Promise.all([loadInfo(), refresh()]).catch((err) => setStatus(err.message));'#10 +
    '  </script>'#10 +
    '</body>'#10 +
    '</html>'#10;
end;

end.
