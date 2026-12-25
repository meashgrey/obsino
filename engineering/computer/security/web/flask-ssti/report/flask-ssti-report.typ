// Web security report: Flask/Jinja2 server-side template injection.
// Leaf node: engineering/computer/security/web/flask-ssti

#let meta = yaml("../keywords.yaml")

#set document(title: meta.title, author: "AshGrey")
#set text(font: ("Libertinus Serif", "Noto Serif CJK SC"), lang: "en", size: 10.5pt)
#set par(justify: true, leading: 0.65em)
#set heading(numbering: "1.")
#show heading: set text(font: ("Libertinus Sans", "Noto Sans CJK SC"))
#show math.equation: set text(font: "Libertinus Math")
#show math.equation.where(block: true): it => block(width: 100%, align(center, it))
#show raw: set text(font: ("Cascadia Code", "Noto Sans Mono CJK SC"))
#show raw.where(block: true): set text(size: 0.72em)
#show raw.where(block: false): set text(fill: orange)
#show link: set text(fill: blue)
#show figure: it => block(width: 100%, align(center, it))
#set table(inset: 4pt, stroke: 0.4pt + luma(190))
#show table: set text(size: 9pt)

#let blue = rgb("#1f6fb2")
#let callout(body) = block(
  width: 100%,
  fill: luma(246),
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.8pt + blue),
  body,
)

#align(center)[
  #text(size: 1.5em, weight: "bold")[#meta.title]
  #v(0.2em)
  #text(fill: gray)[Object: #meta.object · Topic: #meta.topic]
]
#v(0.3em)

#block(width: 100%, fill: luma(246), inset: (x: 10pt, y: 6pt), radius: 2pt)[
  *Keywords:* #meta.keywords.join("; ")
]

#block(width: 100%, fill: luma(250), inset: (x: 9pt, y: 6pt), radius: 2pt, stroke: 0.4pt + luma(200))[
  *Scope note.* All payloads and the Docker application in `src/` are for a
  local, intentionally vulnerable lab environment only. Do not test systems
  without authorization.
]

= Scope and essential question

#callout[
  *How does a server-side template engine turn user input into executable
  expressions, and how does a single arithmetic probe escalate to reading
  configuration and running operating-system commands?*
]

Server-Side Template Injection (SSTI) occurs when user-controlled input is
embedded into a template string and the template engine evaluates it as code
instead of treating it as data. In a Flask application using Jinja2, the
difference between a safe template call and a dangerous one is one function
choice and one missing boundary between data and template source.

= Safe and dangerous Flask rendering

Flask uses Jinja2 as its template engine. Two rendering paths are important:

#table(
  columns: (auto, auto, auto),
  table.header([*Call*], [*Purpose*], [*Security*]),
  [`render_template("file.html", name=data)`], [render a fixed template file], [safe when the file is trusted and data is passed as variables],
  [`render_template_string(template)`], [render a Python string as a template], [dangerous when the string contains user input],
)

The vulnerable application in `../src/docker/flask-ssti/app.py` builds the
template string by formatting the query parameter into HTML:

#raw(read("../src/docker/flask-ssti/app.py"), block: true, lang: "python")

The route `/greet` reads `name` from the query string and passes the resulting
string to `render_template_string`. The developer intended to create an HTML
greeting; Jinja2 instead parses the string as a template and evaluates any
`{{ ... }}` expression inside it.

= Reproducing the lab

The lab directory contains a Docker setup:

```bash
cd src/docker/flask-ssti
docker compose up --build
```

Once the service listens on port 5000, request:

```text
http://127.0.0.1:5000/greet?name={{7*7}}
```

If the response contains `49` rather than the literal `{{7*7}}`, the input was
evaluated by Jinja2. This is the minimal SSTI confirmation probe: arithmetic is
harmless, but it proves the data/code boundary is missing.

The Docker compose file intentionally keeps the Flask debug setting for the
lab. In a real deployment, `debug=True` must never be enabled because the
Werkzeug debug console can become another route to code execution.

= Exploitation chain: from object access to command execution

== Step 1: Read application context

Jinja2 templates can access objects placed in the template context. The Flask
app exposes the configuration object, so a probe such as:

```text
{{config}}
```

returns a dictionary-like representation of application settings. Depending on
the application, this can expose keys, paths, debug flags, or other useful
information. The repository stores the observed probe in
`../src/payloads/config.jinja2`.

== Step 2: Walk Python's object hierarchy

Jinja2 expressions can access Python attributes, which makes Python's own
object model a bridge from template data to imported modules. Common attributes
used in the chain are:

#table(
  columns: (auto, 1.3fr),
  table.header([*Attribute*], [*Purpose*]),
  [`__class__`], [the object's class],
  [`__bases__`], [direct parent classes],
  [`__mro__`], [method resolution order],
  [`__subclasses__()`], [all subclasses of a class],
  [`__init__`], [constructor function object],
  [`__globals__`], [global namespace of a function, including imported modules],
)

From a string object, for example, the expression reaches the `object` base
class:

```text
{{''.__class__.__mro__[1]}}
```

The base class's subclasses include Python classes loaded in the running
process:

```text
{{().__class__.__bases__[0].__subclasses__()}}
```

The return value is a long list of classes. An attacker looks for classes that
lead to module imports or process execution. The file
`../src/payloads/find.py` searches the list for names such as
`subprocess.Popen`, `os._wrap_close`, and `warnings.catch_warnings`, then
reports their indices.

== Step 3: Reach a module and execute a command

Many Python classes expose `__init__.__globals__`, which contains the module
globals where the class or function was defined. If a suitable class is found,
the global namespace can expose `os`, `subprocess`, or `__builtins__`. The
stored payload expressions in `../src/payloads/subprocess-popen.jinja2`
demonstrate this chain:

```text
{{().__class__.__bases__[0].__subclasses__()[INDEX].__init__.__globals__}}
```

```text
{{().__class__.__bases__[0].__subclasses__()[INDEX].__init__
   .__globals__["os"].popen("whoami").read()}}
```

The index `INDEX` depends on the Python version, imported modules, and the
order in which classes were loaded. This is why the lab includes `find.py`:
the class index is not a fixed constant across environments. When a suitable
`os` or `subprocess` reference is reached, `popen("whoami").read()` executes a
shell command and returns its output inside the HTTP response. The same chain
can run arbitrary commands with the privileges of the Flask process.

= Impact

- *Information disclosure.* Configuration, environment variables, file paths,
  and potentially secrets can be read.
- *Remote code execution.* Command execution in the application process can
  lead to file read/write, persistence, lateral movement, and container escape
  depending on privileges.
- *Layered risk.* Debug mode, weak container isolation, mounted secrets, and
  excessive process privileges make a simple template bug much more damaging.

= Mitigation

#table(
  columns: (auto, 1.3fr),
  table.header([*Control*], [*Reason*]),
  [Use `render_template` with a fixed file], [user input enters as a variable value, not as template source],
  [Never pass user input to `render_template_string`], [removes the direct injection point],
  [Keep user data separate from template expressions], [data cannot become executable syntax],
  [Autoescaping and output encoding], [reduces HTML/script injection as a separate layer],
  [Disable `debug=True` in production], [removes debugger and console exposure],
  [Least-privilege process and container], [limits impact if other vulnerabilities exist],
  [Sandbox only with a maintained, reviewed configuration], [sandbox escapes are common in general-purpose template engines],
  [Validation and allowlists as defense in depth], [useful but not a substitute for correct rendering APIs],
)

The most important fix is architectural: templates should be fixed, trusted
files, and user input should be passed as data variables. Blocking `{{` in
input is brittle and can often be bypassed by alternate encodings or engine
features.

= Conclusion

Flask SSTI begins with a small API misuse: rendering a template string built
from request data. The `{{7*7}}` probe confirms expression evaluation, and
Python's object model then provides a path from template objects to modules and
command execution. Understanding each step - from rendering boundary to object
traversal to process execution - makes both detection and mitigation clearer
than treating the vulnerability as a black-box payload trick.

= References

- Flask documentation, *Templates*: https://flask.palletsprojects.com/en/stable/templating/
- Jinja2 documentation: https://jinja.palletsprojects.com/
- OWASP, *Server-Side Template Injection*:
  https://owasp.org/www-project-web-security-testing-guide/latest/4-Web_Application_Security_Testing/07-Input_Validation_Testing/18-Testing_for_Server-side_Template_Injection
- PortSwigger Web Security Academy, *Server-side template injection*:
  https://portswigger.net/web-security/server-side-template-injection
- SSTImap: https://github.com/vladko312/SSTImap
- Lab source and payloads: `src/docker/flask-ssti/` and `src/payloads/`.
