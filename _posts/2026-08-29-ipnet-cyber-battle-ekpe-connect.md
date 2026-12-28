---
title: "IPNET CYBER BATTLE 2026: Ekpe Connect (Web)"
description: "A Spring Boot Actuator left wide open leads to a SpEL injection and arbitrary file read. From robots.txt to the flag, step by step."
date: 2026-08-29 10:00:00 +0000
categories: [Writeups, IPNET CYBER BATTLE 2026]
hidden: true
tags: [ctf, ipnet-cyber-battle, web, spring-boot, spel, rce, actuator]
image:
  path: /assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-01.png
  alt: The Ekpe Connect platform home page
---

This is the first of the write-ups I managed to finish for the IPNET CYBER BATTLE 2026 challenges. It is a web challenge that chains a classic misconfiguration into full code execution on the server.

## Challenge Summary

| Attribute | Details |
|:---|:---|
| **Event** | IPNET CYBER BATTLE 2026 |
| **Category** | Web |
| **Flag** | `IPNET{qu0t4s_gl1dji_p4s_s4ndb0x3s}` |
| **Connection** | `http://challenge.ipnetcyberbattle.net:4002` |
| **Challenge author** | p0w3r0ff |
| **Solved by** | **5KY11D01** |

---

## Challenge Description

> The traditional committee of Glidji has just put EkpeConnect online, an internal platform for the Epe-Ekpe festivities: registration of the neighbourhood delegations and organisation of the contributions.
>
> The committee claims the confidential data stays reserved for authorised members. You are asked to verify that access.
>
> Flag format: `IPNET{...}`

---

## Step 1: First Look at the Site

The first move is to open the site in a browser and see what it looks like.

![The Ekpe Connect platform home page](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-01.png){: .shadow .rounded-10 }

It is a platform for the Glidji delegations: it handles neighbourhood registration, tracking of delegates and the organisation of contributions for the season.

Before clicking anything in the interface, there is a handful of standard files and locations that almost every site has, and that cost zero effort to check with a simple GET request.

**1. `robots.txt`**

Sites use this file to tell search engines "do not index these pages". To do that, the site has to list the paths it wants hidden. The result is often an involuntary information leak: the site literally tells you "here are the sensitive things, do not look at them". `curl` is a command line tool that sends and receives data over network protocols such as HTTP and HTTPS, so one request is enough.

```bash
curl http://target.com/robots.txt
```

**2. Default error pages**

Reading the page source (Ctrl+U) and watching the background network requests (the Network tab, F12) often reveals hidden API calls.

**3. Known frameworks**

If HTTP headers, error paths or page structure point to a known framework (Spring Boot, Django, Laravel), that framework usually has standard endpoints worth trying.

So let us start with `robots.txt`. It can be done two ways. Either with `curl`:

![robots.txt fetched with curl](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-02.png){: .shadow .rounded-10 }

Or directly in the browser by visiting `http://challenge.ipnetcyberbattle.net:4002/robots.txt`:

![robots.txt in the browser](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-03.png){: .shadow .rounded-10 }

Both give the same thing, and it is already interesting:

```text
User-agent: *
Disallow: /actuator
Disallow: /api/quota
```

- **`/actuator`** is a very specific name. It exists almost only in one context: **Spring Boot**, a Java backend framework. So this web application very likely runs on Java.
- **`/api/quota`** is less obvious, but it smells like a custom business endpoint rather than a framework default. We will come back to it once we have more ammunition.

## Step 2: Spring Boot Actuator, Wide Open

Actuator is an optional module you can add to a Spring Boot app to get built-in monitoring and administration tools. When the app runs in production, you want to check "is it healthy?", "what is its config?", "what requests does it get?" without connecting to the server directly.

To do that, Actuator exposes a series of HTTP endpoints. Classic examples:

| Endpoint | What it shows |
|:---|:---|
| `/actuator/health` | Is the app alive? (usually harmless) |
| `/actuator/info` | General info about the app (usually harmless) |
| `/actuator/env` | **All environment variables and config properties** |
| `/actuator/beans` | The list of internal objects Spring manages |
| `/actuator/mappings` | All the routes the app exposes |
| `/actuator/heapdump` | A full dump of the app's memory |

In theory these endpoints should be protected by authentication, or disabled in production. But a lot of developers forget to secure them, or leave them on their development defaults, and that goes straight to production. If `/actuator/env` is reachable **without a password**, anyone can read database passwords, API keys, internal secrets, and config notes the developers thought were private.

So let us visit `/actuator`:

![The Actuator endpoint listing](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-04.png){: .shadow .rounded-10 }

We see a list of available links, and the most important one here is **`env`**, the juiciest. One important detail: the fact that `env` appears at all means the developers explicitly widened the Actuator exposure. If they had secured it, it would not be visible here.

Let us click through to `/actuator/env`:

![The env endpoint output](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-05.png){: .shadow .rounded-10 }

Now we search the page (Ctrl+F) for **`ekpeconnect`**, because that is the project name, so the developers' custom properties probably start with that prefix (a very common Spring Boot convention: `appname.property`).

![Searching for ekpeconnect in env](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-06.png){: .shadow .rounded-10 }

The project name appears four times. Analysing those four results, the last ones give us something exploitable:

![The internal note in env](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-07.png){: .shadow .rounded-10 }

```text
ekpeconnect.internal-note = "Quota calculation module (api/quota/formula) still in beta,
do not expose publicly before adding SpEL sandboxing."
```

- **"Quota calculation module (api/quota/formula)"** gives the exact URL of the vulnerable endpoint, which we had partly guessed via `robots.txt` (`/api/quota`).
- **"still in beta"** translates to: not finished, not secured.
- **"SpEL sandboxing"** is the key technical word. It says the endpoint evaluates **SpEL (Spring Expression Language)**, and that it is not yet sandboxed, that is, not restricted. In plain terms: "we know it is dangerous but we have not added the guard rails yet."

## Step 3: What is SpEL, Concretely?

Spring Expression Language is a mini expression language built into Spring. Normally it is used for harmless things, like defining a config value dynamically.

The problem: if an application takes **user input** and evaluates it *directly* as a SpEL expression, without restriction, then we are not just doing arithmetic. SpEL has access to the **entire Java runtime**: you can call static methods, manipulate files, execute arbitrary code. It is the Java equivalent of calling `eval()` in Python or JavaScript on raw user input, that is, a **code injection** flaw.

Let us first send a simple GET request to the endpoint:

![The 405 error on the formula endpoint](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-08.png){: .shadow .rounded-10 }

```text
status = 405
type = Method Not Allowed
```

- `status=405` is a precise HTTP code. It does NOT mean "this page does not exist" (that is 404). It means **"this page exists, but you are using the wrong HTTP method to reach it."**
- The most common methods: **GET** = "give me information" (what the browser does by default), **POST** = "here is some data, process it" (used for forms and data submission).

A plain GET cannot easily carry complex data (only the URL). The `/api/quota/formula` endpoint needs to receive a **formula**, so it expects a **POST** with a request body (the JSON containing the formula). This matches the developers' note: "quota calculation", you have to *send* it something to compute.

Since the browser cannot easily do a POST with custom JSON, we switch to the terminal and use `curl`. We send a POST with a JSON body containing the `formula` field, set to a very simple expression to start: `1+1`. The idea: if the server answers `2` (the computed result, not the text `1+1`), we have proof the field is **evaluated**, not just echoed.

```bash
curl -X POST http://challenge.ipnetcyberbattle.net:4002/api/quota/formula \
  -H "Content-Type: application/json" \
  -d '{"formula": "1+1"}'
```

- `-X POST` forces the HTTP method to POST.
- `-H "Content-Type: application/json"` tells the server "what I am sending is JSON".
- `-d '{...}'` is the request body.

![The server returns 2 for 1+1](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-09.png){: .shadow .rounded-10 }

**Confirmed: the server evaluated `1+1` and returned `2`.** It did not echo the text we sent, it computed it. That is proof the `formula` field goes through an expression evaluator (SpEL, as the note predicted), not just stored as is.

## Step 4: Proving It Is Not Just a Calculator

Evaluating `1+1` could technically be a limited maths parser. What we want to prove now is that SpEL gives us access to **real Java code**, not just `+ - * /`.

```bash
curl -X POST http://challenge.ipnetcyberbattle.net:4002/api/quota/formula \
  -H "Content-Type: application/json" \
  -d '{"formula": "T(java.lang.System).getProperty(\"user.name\")"}'
```

Decomposing the SpEL expression `T(java.lang.System).getProperty("user.name")`:

- **`T(java.lang.System)`**: the `T(...)` operator in SpEL means "Type". It references a full Java class by its complete name. `java.lang.System` exists in every Java program and gives access to runtime information.
- **`.getProperty("user.name")`**: once we have the `System` class, we call its static method `getProperty(...)`, which reads system properties. `"user.name"` holds the name of the system user running the Java process.

![The server returns the user spring](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-10.png){: .shadow .rounded-10 }

```json
{"formula":"T(java.lang.System).getProperty(\"user.name\")","result":"spring"}
```

**`result: "spring"`** is exactly the system user we spotted earlier in `/actuator/env`. This confirms two things at once:

1. The server really executes our SpEL expression, not just basic maths.
2. It has **full access to the Java runtime**: we just called a real static JVM method and retrieved a real system value.

This is a **Remote Code Execution (RCE)**: a remote attacker (us, in this controlled context) can make the server execute arbitrary code. If we can call `System.getProperty()`, we can call *any* other Java class the same way with `T(...)`, including classes that reach the file system, run system commands (`Runtime`), or the network.

## Step 5: The Classic Reflex, and Why It Fails

With this kind of Java access, the instinctive move is to run a **system command**, as if opening a terminal on the remote server. In Java, that goes through the `Runtime` class.

```bash
curl -X POST http://challenge.ipnetcyberbattle.net:4002/api/quota/formula \
  -H "Content-Type: application/json" \
  -d '{"formula": "T(java.lang.Runtime).getRuntime().exec(\"id\")"}'
```

![The Runtime exec attempt returns a Process handle](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-11.png){: .shadow .rounded-10 }

```json
{"formula":"...exec(\"id\")","result":"Process[pid=89698, exitValue=\"not exited\"]"}
```

**It did not fail, but it does not tell us much either.**

- `Runtime.exec("id")` was indeed **launched**, a real process started (`pid=89698`).
- But `exitValue="not exited"` means Java immediately returned a `Process` object (a handle to the launched process) **without waiting for it to finish, and without capturing its output**.

In Java, `Runtime.exec()` is **asynchronous**: it just starts the process and hands control back. To see the result of `id`, you would have to wait for the process (`process.waitFor()`) and read its output stream (`process.getInputStream()`). Our one-line SpEL expression cannot easily chain those steps. And even if it could, we have no proof the `id` command exists in this minimal container.

**This test is inconclusive.** The Java process was "launched" in the process-management sense, but we have no usable output.

## Step 6: Change of Strategy, Native File Access

Our goal is the flag, which is very likely a file sitting somewhere in the container's file system, most often `flag.txt`.

Instead of running a *shell command* to read a file (`cat flag.txt`), we use the Java classes that do it **natively, without a shell at all**:

- **`java.io.File`**: represents a file or directory, can list a directory's contents (`listFiles()`).
- **`java.nio.file.Files`**: modern API to read and write files, notably `readAllBytes()`.
- **`java.nio.file.Paths`**: builds a path object from a string.

These classes never go through a shell, they make direct system calls handled by the JVM. So even in an ultra-minimal container with no `/bin/sh`, they work perfectly.

### Step 6.1: List the App Directory

We know from `/actuator/env` that the app runs in `/app` (`PWD: "/app"`, `java.class.path: /app/app.jar`). Let us list it:

```bash
curl -X POST http://challenge.ipnetcyberbattle.net:4002/api/quota/formula \
  -H "Content-Type: application/json" \
  -d '{"formula": "T(java.util.Arrays).toString(new java.io.File(\"/app\").listFiles())"}'
```

- `new java.io.File("/app")` creates an object representing the `/app` directory.
- `.listFiles()` returns the list of files and directories inside (an array).
- `T(java.util.Arrays).toString(...)` converts the array into readable text (a Java array printed directly would give something unreadable like `[Ljava.io.File;@1a2b3c`).

![The listing of /app](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-12.png){: .shadow .rounded-10 }

![flag.txt highlighted in the listing](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-13.png){: .shadow .rounded-10 }

```json
"result": "[/app/flag.txt, /app/app.jar, /app/entrypoint.sh]"
```

**Three files in `/app`, and the first one is exactly what we were looking for: `/app/flag.txt`.**

- `/app/app.jar`: the application's own executable (the one referenced in `java.class.path`).
- `/app/entrypoint.sh`: a container startup script. Its presence is a little ironic: it means a shell *was* available at build or startup, but probably not kept in the final runtime image, which explains why `Runtime.exec()` could not really run anything earlier.
- `/app/flag.txt`: our target.

### Step 6.2: Read the File

```bash
curl -X POST http://challenge.ipnetcyberbattle.net:4002/api/quota/formula \
  -H "Content-Type: application/json" \
  -d '{"formula": "new String(T(java.nio.file.Files).readAllBytes(T(java.nio.file.Paths).get(\"/app/flag.txt\")))"}'
```

Decomposing the expression from the inside out:

- **`T(java.nio.file.Paths).get("/app/flag.txt")`**: turns the string into a `Path` object.
- **`T(java.nio.file.Files).readAllBytes(...)`**: reads the whole file as a raw byte array.
- **`new String(...)`**: converts those raw bytes into readable text.

So the full expression reads: *"take the path `/app/flag.txt`, read all its bytes, convert them to readable text."*

![The flag is read](/assets/img/posts/ipnet-cyber-battle-2026/ekpe-connect-14.png){: .shadow .rounded-10 }

And the flag shows itself:

```text
IPNET{qu0t4s_gl1dji_p4s_s4ndb0x3s}
```

## In Summary: A Chain of Misconfigurations

```text
Layer 1: robots.txt reveals sensitive paths
    (instead of protecting them, the devs just asked robots not to index them)
Layer 2: Actuator /env exposed without authentication
    (meant to be protected in prod, left open)
Layer 3: Actuator /env reveals a developer note in clear text
    (the devs should never have left such an explicit comment in an accessible config)
Layer 4: The quota/formula endpoint evaluates SpEL without a sandbox
    (the real technical vulnerability: user code executed without restriction)
Layer 5: No shell in the container
    (a good security practice, but bypassable through the Java API directly)
Result: arbitrary file read, flag.txt accessible
```

Each layer, taken alone, is a classic and real bad practice found in production code, not just in CTFs:

- Actuator left wide open is very common in real life, among the top Spring Boot misconfigurations.
- SpEL injection is a real vulnerability class (CWE-917) behind real critical CVEs (for example Spring Cloud Function in 2022).
- A shell-less container is a good hardening practice, but it only reduces the risk; it does not eliminate it if the real flaw (code injection) stays open.

### The Most Important Point

The "hiding" of the flag relied entirely on the assumption that **nobody could execute arbitrary code on the server**. Once that assumption falls (the SpEL injection), every downstream protection (no shell, no public endpoint for the file) becomes an obstacle to bypass rather than an unbreakable wall, because with pure Java code we have access to everything the application itself can see, including its own file system.

### How to Prevent It

In a real vulnerability chain like this, each layer should be patched independently (defence in depth), but if only one had to be fixed in absolute priority, it would be the **SpEL injection**: it is what turns a simple information leak (a misconfigured Actuator) into a total compromise (arbitrary code execution, file read).

The critical flaw is the `/api/quota/formula` endpoint, which evaluates a user-supplied SpEL expression with a full context. Either replace SpEL with a real restricted maths library (no access to Java classes), or, if SpEL must stay, move to a `SimpleEvaluationContext` that disables type access (`T(...)`), object instantiation (`new`) and arbitrary method calls, combined with strict input validation (digits and maths operators only). In parallel, disable public exposure of Spring Boot Actuator beyond a strict `health`, disable `show-values=always`, and move any admin endpoints that must stay reachable to a separate, authenticated port. Finally, remove from `robots.txt` any reference to genuinely sensitive paths, and make sure no internal note, secret or sensitive comment is left in configuration files that could be exposed in production.

Challenge solved by **5KY11D01**.
