"""Guestbook demo: messages are stored in RDS MySQL; credentials come from Secrets Manager."""
import html
import json
import os
import socket

import boto3
import pymysql
from flask import Flask, redirect, request

app = Flask(__name__)
_creds = {}


def get_conn():
    if not _creds:
        sm = boto3.client("secretsmanager")
        secret = json.loads(sm.get_secret_value(SecretId=os.environ["DB_SECRET_ARN"])["SecretString"])
        _creds.update(user=secret["username"], password=secret["password"])
    conn = pymysql.connect(
        host=os.environ["DB_HOST"],
        user=_creds["user"],
        password=_creds["password"],
        database=os.environ["DB_NAME"],
        connect_timeout=5,
        autocommit=True,
    )
    with conn.cursor() as cur:
        cur.execute(
            "CREATE TABLE IF NOT EXISTS messages ("
            "id INT AUTO_INCREMENT PRIMARY KEY, author VARCHAR(50), body VARCHAR(200), "
            "server VARCHAR(100), created TIMESTAMP DEFAULT CURRENT_TIMESTAMP)"
        )
    return conn


CSS = """
:root{--navy:#14213D;--blue:#2F6FEB;--amber:#F2A93B;--bg:#F3F5F9;--muted:#667085}
*{box-sizing:border-box}
body{margin:0;font-family:'Segoe UI',Arial,sans-serif;background:var(--bg);color:var(--navy)}
header{background:linear-gradient(135deg,#14213D,#2F6FEB);color:#fff;padding:48px 16px 80px;text-align:center}
header h1{margin:0 0 8px;font-size:2.2rem}
header p{margin:0;opacity:.85}
main{max-width:760px;margin:-48px auto 40px;padding:0 16px}
.card{background:#fff;border-radius:14px;box-shadow:0 6px 24px rgba(20,33,61,.12);padding:24px;margin-bottom:24px}
.status{display:flex;flex-wrap:wrap;gap:12px}
.pill{background:#EEF3FF;border-radius:999px;padding:8px 16px;font-size:.9rem}
.pill b{color:var(--blue)}
.pill.ok b{color:#12805C}.pill.bad b{color:#B42318}
h2{margin:0 0 16px;font-size:1.2rem}
form{display:grid;gap:12px}
input{width:100%;padding:12px 14px;border:1px solid #D0D5DD;border-radius:8px;font-size:1rem}
input:focus{outline:2px solid var(--blue);border-color:var(--blue)}
button{background:var(--blue);color:#fff;border:0;border-radius:8px;padding:12px 20px;font-size:1rem;font-weight:600;cursor:pointer}
button:hover{background:#1E5AD0}
.msg{display:flex;gap:14px;padding:14px 0;border-bottom:1px solid #EAECF0}
.msg:last-child{border-bottom:0}
.avatar{flex:none;width:44px;height:44px;border-radius:50%;background:var(--amber);color:var(--navy);display:flex;align-items:center;justify-content:center;font-weight:700}
.msg .who{font-weight:600}
.msg .body{margin:2px 0 6px;word-break:break-word}
.msg small{color:var(--muted)}
.empty{color:var(--muted);text-align:center;padding:16px}
.err{background:#FEF3F2;color:#B42318;border-radius:8px;padding:12px}
footer{text-align:center;color:var(--muted);font-size:.85rem;padding-bottom:32px}
"""

PAGE = """<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Terraform Cloud Project</title><style>{css}</style></head><body>
<header><h1>Terraform Cloud Project</h1>
<p>Highly available web app on AWS &middot; Load Balancer &rarr; Auto Scaling &rarr; RDS MySQL</p></header>
<main>
<section class="card"><div class="status">
<span class="pill">Answered by server: <b>{host}</b></span>
<span class="pill {dbclass}">Database: <b>{dbstate}</b></span>
</div></section>
<section class="card"><h2>Leave a message</h2>
<form method="post" action="/post">
<input name="author" placeholder="Your name" maxlength="50" required>
<input name="body" placeholder="Your message" maxlength="200" required>
<button type="submit">Send</button></form></section>
<section class="card"><h2>Latest messages</h2>{items}</section>
</main>
<footer>Deployed with Terraform and GitHub Actions</footer></body></html>"""


def render_message(author, body, server, created):
    initial = html.escape((author.strip()[:1] or "?").upper())
    return (
        '<div class="msg"><div class="avatar">{}</div><div>'
        '<div class="who">{}</div><div class="body">{}</div>'
        "<small>{} &middot; saved via {}</small></div></div>"
    ).format(initial, html.escape(author), html.escape(body), created, html.escape(server))


@app.route("/")
def index():
    host = html.escape(socket.gethostname())
    try:
        conn = get_conn()
        with conn.cursor() as cur:
            cur.execute("SELECT author, body, server, created FROM messages ORDER BY id DESC LIMIT 10")
            rows = cur.fetchall()
        conn.close()
        items = "".join(render_message(a, b, s, c) for a, b, s, c in rows) or '<div class="empty">No messages yet. Be the first!</div>'
        dbstate, dbclass = "connected", "ok"
    except Exception as exc:  # keep answering 200 so the load balancer keeps the server in service
        items = '<div class="err">Database unavailable: {}</div>'.format(html.escape(str(exc)[:120]))
        dbstate, dbclass = "unreachable", "bad"
    return PAGE.format(css=CSS, host=host, dbstate=dbstate, dbclass=dbclass, items=items)


@app.route("/post", methods=["POST"])
def post():
    author = request.form.get("author", "")[:50].strip()
    body = request.form.get("body", "")[:200].strip()
    if author and body:
        conn = get_conn()
        with conn.cursor() as cur:
            cur.execute(
                "INSERT INTO messages (author, body, server) VALUES (%s, %s, %s)",
                (author, body, socket.gethostname()),
            )
        conn.close()
    return redirect("/")
