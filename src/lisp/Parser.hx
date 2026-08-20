package lisp;

import lisp.Sexpr;

class Parser {
	private var src:String;
	private var pos:Int = 0;
	private var len:Int = 0;

	public function new(source:String) {
		this.src = source;
		this.len = source.length;
	}

	public static function parseAll(source:String):Array<Sexpr> {
		var parser = new Parser(source);
		return parser.parseProgram();
	}

	public static function parseOne(source:String):Sexpr {
		var exprs = parseAll(source);
		if (exprs.length == 0) return LNil;
		return exprs[0];
	}

	public function parseProgram():Array<Sexpr> {
		var exprs:Array<Sexpr> = [];
		while (true) {
			skipWhitespaceAndComments();
			if (pos >= len) break;
			exprs.push(parseForm());
		}
		return exprs;
	}

	private function parseForm():Sexpr {
		skipWhitespaceAndComments();
		if (pos >= len) return LNil;

		var ch = src.charAt(pos);

		if (ch == '(') {
			return parseList();
		} else if (ch == '[') {
			return parseVector();
		} else if (ch == '{') {
			return parseMap();
		} else if (ch == "'") {
			pos++;
			return LList([LSymbol("quote"), parseForm()]);
		} else if (ch == '`') {
			pos++;
			return LList([LSymbol("syntax-quote"), parseForm()]);
		} else if (ch == '~') {
			pos++;
			return LList([LSymbol("unquote"), parseForm()]);
		} else if (ch == '"') {
			return parseString();
		} else if (ch == ':') {
			return parseKeyword();
		} else {
			return parseAtomOrSymbol();
		}
	}

	private function parseList():Sexpr {
		pos++; // skip '('
		var items:Array<Sexpr> = [];
		while (true) {
			skipWhitespaceAndComments();
			if (pos >= len) throw "Unbalanced '(' — missing ')'";
			if (src.charAt(pos) == ')') {
				pos++;
				break;
			}
			items.push(parseForm());
		}
		return LList(items);
	}

	private function parseVector():Sexpr {
		pos++; // skip '['
		var items:Array<Sexpr> = [];
		while (true) {
			skipWhitespaceAndComments();
			if (pos >= len) throw "Unbalanced '[' — missing ']'";
			if (src.charAt(pos) == ']') {
				pos++;
				break;
			}
			items.push(parseForm());
		}
		return LVector(items);
	}

	private function parseMap():Sexpr {
		pos++; // skip '{'
		var pairs:Array<{key:Sexpr, val:Sexpr}> = [];
		while (true) {
			skipWhitespaceAndComments();
			if (pos >= len) throw "Unbalanced '{' — missing '}'";
			if (src.charAt(pos) == '}') {
				pos++;
				break;
			}
			var key = parseForm();
			skipWhitespaceAndComments();
			if (pos >= len || src.charAt(pos) == '}') {
				throw "Map literal has a key without a value";
			}
			var val = parseForm();
			pairs.push({key: key, val: val});
		}
		return LMap(pairs);
	}

	private function parseString():Sexpr {
		pos++; // skip open quote
		var start = pos;
		var buf = new StringBuf();
		while (pos < len) {
			var ch = src.charAt(pos);
			if (ch == '"') {
				pos++;
				return LString(buf.toString());
			} else if (ch == '\\' && pos + 1 < len) {
				pos++;
				var next = src.charAt(pos);
				if (next == 'n') buf.add("\n");
				else if (next == 't') buf.add("\t");
				else buf.add(next);
			} else {
				buf.add(ch);
			}
			pos++;
		}
		return LString(buf.toString());
	}

	private function parseKeyword():Sexpr {
		pos++; // skip ':'
		var start = pos;
		while (pos < len && isSymbolChar(src.charAt(pos))) {
			pos++;
		}
		var name = src.substring(start, pos);
		return LKeyword(name);
	}

	private function parseAtomOrSymbol():Sexpr {
		var start = pos;
		while (pos < len && isSymbolChar(src.charAt(pos))) {
			pos++;
		}
		var token = src.substring(start, pos);

		if (token == "nil") return LNil;
		if (token == "true") return LBool(true);
		if (token == "false") return LBool(false);

		var intVal = Std.parseInt(token);
		if (intVal != null && '${intVal}' == token) {
			return LInt(intVal);
		}

		var floatVal = Std.parseFloat(token);
		if (!Math.isNaN(floatVal) && token.indexOf(".") != -1) {
			return LFloat(floatVal);
		}

		return LSymbol(token);
	}

	private function skipWhitespaceAndComments():Void {
		while (pos < len) {
			var ch = src.charAt(pos);
			if (ch == ' ' || ch == '\t' || ch == '\r' || ch == '\n' || ch == ',') {
				pos++;
			} else if (ch == ';') {
				while (pos < len && src.charAt(pos) != '\n') {
					pos++;
				}
			} else {
				break;
			}
		}
	}

	private function isSymbolChar(ch:String):Bool {
		if (ch == "" || ch == " " || ch == "\t" || ch == "\r" || ch == "\n") return false;
		if (ch == "(" || ch == ")" || ch == "[" || ch == "]" || ch == "{" || ch == "}") return false;
		if (ch == '"' || ch == ';' || ch == ',') return false;
		return true;
	}
}
