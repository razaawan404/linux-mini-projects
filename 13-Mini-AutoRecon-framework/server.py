from flask import Flask, make_response, request

app = Flask(__name__)

ALLOWED_METHODS = ["GET", "PUT", "DELETE", "TRACE", "OPTIONS", "HEAD"]

def handle_method():
    method = request.method
    if method == "PUT":
        return "PUT accepted", 200
    elif method == "DELETE":
        return "DELETE accepted", 200
    elif method == "TRACE":
        return request.data, 200
    elif method == "OPTIONS":
        response = make_response("", 200)
        response.headers["Allow"] = "GET, PUT, DELETE, TRACE, OPTIONS, HEAD"
        return response
    return None

@app.route("/", methods=ALLOWED_METHODS)
def index():
    result = handle_method()
    if result:
        return result
    response = make_response("""
        <html>
        <body>
            <script src='jquery.min.js'></script>
            <div class='wp-content'>hello</div>
            <input name='__VIEWSTATE' value='xyz'/>
        </body>
        </html>
    """)
    response.headers["Server"] = "Apache/2.4.41"
    response.headers["X-Powered-By"] = "PHP/7.4.3"
    response.headers["Set-Cookie"] = "PHPSESSID=abc123"
    return response

@app.route("/login", methods=["POST"])
def login():
    username = request.form.get("username")
    password = request.form.get("password")
    if username == "admin" and password == "sysAdmin":
        return {"status": "success", "message": "Welcome admin!"}, 200
    return {"status": "fail", "message": "Invalid credentials"}, 401

@app.route("/.env", methods=ALLOWED_METHODS)
def env():
    result = handle_method()
    if result: return result
    return "DB_PASS=supersecret\nAPI_KEY=abc123", 200

@app.route("/admin", methods=ALLOWED_METHODS)
def admin():
    result = handle_method()
    if result: return result
    return "<h1>Admin Panel</h1>", 200

@app.route("/backup.zip", methods=ALLOWED_METHODS)
def backup():
    result = handle_method()
    if result: return result
    return "fake zip content", 200

@app.route("/uploads", methods=ALLOWED_METHODS)
def uploads():
    result = handle_method()
    if result: return result
    return "<h1>Index of /uploads</h1>", 200

@app.route("/phpinfo.php", methods=ALLOWED_METHODS)
def phpinfo():
    result = handle_method()
    if result: return result
    return "<h1>PHP Info</h1>", 200

@app.route("/robots.txt", methods=ALLOWED_METHODS)
def robots():
    result = handle_method()
    if result: return result
    return "User-agent: *\nDisallow: /admin", 200

@app.route("/.git/HEAD", methods=ALLOWED_METHODS)
def git():
    result = handle_method()
    if result: return result
    return "ref: refs/heads/main", 200

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=True)
