package lisp;

import lisp.Sexpr;

class Eval {
	public static function createDefaultEnv():Env {
		var env = new Env();

		// Built-in arithmetic & predicates
		env.set("+", LList([])); // Marker for primitive handled in eval
		env.set("-", LList([]));
		env.set("*", LList([]));
		env.set("/", LList([]));
		env.set("=", LList([]));
		env.set("<", LList([]));
		env.set(">", LList([]));
		env.set("nil?", LList([]));

		// Collections & sequences
		env.set("first", LList([]));
		env.set("rest", LList([]));
		env.set("conj", LList([]));
		env.set("get", LList([]));
		env.set("assoc", LList([]));
		env.set("count", LList([]));
		env.set("map", LList([]));
		env.set("filter", LList([]));
		env.set("reduce", LList([]));
		env.set("str", LList([]));

		// Special forms & paradigms
		env.set("fn", LList([]));
		env.set("defn", LList([]));
		env.set("syntax-quote", LList([]));
		env.set("fold", LList([]));
		env.set("gate", LList([]));

		return env;
	}

	public static function eval(expr:Sexpr, env:Env):Sexpr {
		return switch (expr) {
			case LNil, LBool(_), LInt(_), LFloat(_), LString(_), LKeyword(_), LClosure(_, _, _):
				expr;

			case LSymbol(name):
				if (env.exists(name)) {
					env.get(name);
				} else {
					throw 'Unbound symbol: $name';
				}

			case LVector(items):
				LVector(items.map(e -> eval(e, env)));

			case LMap(pairs):
				LMap(pairs.map(p -> {key: eval(p.key, env), val: eval(p.val, env)}));

			case LList(items):
				if (items.length == 0) return LNil;
				evalList(items, env);
		};
	}

	private static function evalList(items:Array<Sexpr>, env:Env):Sexpr {
		var head = items[0];

		switch (head) {
			case LSymbol("quote"):
				return items.length > 1 ? items[1] : LNil;

			case LSymbol("syntax-quote"):
				if (items.length < 2) return LNil;
				return evalSyntaxQuote(items[1], env);

			case LSymbol("def"):
				if (items.length < 3) return LNil;
				var symName = switch (items[1]) {
					case LSymbol(n): n;
					case _: return LNil;
				};
				var val = eval(items[2], env);
				env.set(symName, val);
				return val;

			case LSymbol("fn"):
				if (items.length < 3) return LNil;
				var params:Array<String> = switch (items[1]) {
					case LVector(arr), LList(arr):
						arr.map(p -> switch (p) {
							case LSymbol(n): n;
							case _: "";
						}).filter(n -> n != "");
					case _: [];
				};
				var body = items.slice(2);
				return LClosure(params, body, env);

			case LSymbol("defn"):
				if (items.length < 4) return LNil;
				var name = switch (items[1]) {
					case LSymbol(n): n;
					case _: return LNil;
				};
				var fnForm = LList([LSymbol("fn"), items[2]].concat(items.slice(3)));
				var closure = eval(fnForm, env);
				env.set(name, closure);
				return closure;

			case LSymbol("let"):
				if (items.length < 3) return LNil;
				var localEnv = new Env(env);
				switch (items[1]) {
					case LVector(bindings):
						var i = 0;
						while (i < bindings.length) {
							var name = switch (bindings[i]) {
								case LSymbol(n): n;
								case _: "";
							};
							var val = (i + 1 < bindings.length) ? eval(bindings[i + 1], localEnv) : LNil;
							if (name != "") localEnv.set(name, val);
							i += 2;
						}
					case _:
				}
				var result:Sexpr = LNil;
				for (idx in 2...items.length) {
					result = eval(items[idx], localEnv);
				}
				return result;

			case LSymbol("if"):
				if (items.length < 3) return LNil;
				var cond = eval(items[1], env);
				var isTrue = switch (cond) {
					case LBool(b): b;
					case LNil: false;
					case _: true;
				};
				if (isTrue) {
					return eval(items[2], env);
				} else if (items.length > 3) {
					return eval(items[3], env);
				}
				return LNil;

			case LSymbol("fold"):
				if (items.length < 2) return LMap([]);
				var ledgerExpr = eval(items[1], env);
				return foldLedger(ledgerExpr);

			case LSymbol("gate"):
				if (items.length < 2) return LMap([{key: LKeyword("ok"), val: LBool(false)}]);
				var target = eval(items[1], env);
				return Gates.validate(target);

			case LSymbol("+"):
				var sum = 0;
				for (i in 1...items.length) {
					var v = eval(items[i], env);
					switch (v) {
						case LInt(n): sum += n;
						case LFloat(f): sum += Std.int(f);
						case _:
					}
				}
				return LInt(sum);

			case LSymbol("-"):
				if (items.length < 2) return LInt(0);
				var first = switch (eval(items[1], env)) {
					case LInt(n): n;
					case _: 0;
				};
				if (items.length == 2) return LInt(-first);
				for (i in 2...items.length) {
					switch (eval(items[i], env)) {
						case LInt(n): first -= n;
						case _:
					}
				}
				return LInt(first);

			case LSymbol("*"):
				var prod = 1;
				for (i in 1...items.length) {
					switch (eval(items[i], env)) {
						case LInt(n): prod *= n;
						case _:
					}
				}
				return LInt(prod);

			case LSymbol("/"):
				if (items.length < 2) return LInt(0);
				var first = switch (eval(items[1], env)) {
					case LInt(n): n;
					case _: 0;
				};
				if (items.length == 2) return LInt(first == 0 ? 0 : Std.int(1 / first));
				for (i in 2...items.length) {
					switch (eval(items[i], env)) {
						case LInt(n): if (n != 0) first = Std.int(first / n);
						case _:
					}
				}
				return LInt(first);

			case LSymbol("="):
				if (items.length < 3) return LBool(true);
				var a = eval(items[1], env);
				var b = eval(items[2], env);
				return LBool(SexprUtils.equals(a, b));

			case LSymbol("nil?"):
				if (items.length < 2) return LBool(true);
				var v = eval(items[1], env);
				return LBool(v == LNil);

			case LSymbol("str"):
				var buf = new StringBuf();
				for (i in 1...items.length) {
					var v = eval(items[i], env);
					switch (v) {
						case LString(s): buf.add(s);
						case _: buf.add(SexprUtils.toString(v));
					}
				}
				return LString(buf.toString());

			case LSymbol("first"):
				if (items.length < 2) return LNil;
				var seq = eval(items[1], env);
				return switch (seq) {
					case LList(arr), LVector(arr): arr.length > 0 ? arr[0] : LNil;
					case _: LNil;
				};

			case LSymbol("rest"):
				if (items.length < 2) return LNil;
				var seq = eval(items[1], env);
				return switch (seq) {
					case LList(arr): LList(arr.slice(1));
					case LVector(arr): LVector(arr.slice(1));
					case _: LNil;
				};

			case LSymbol("conj"):
				if (items.length < 3) return LNil;
				var seq = eval(items[1], env);
				var item = eval(items[2], env);
				return switch (seq) {
					case LVector(arr):
						var next = arr.copy();
						next.push(item);
						LVector(next);
					case LList(arr):
						var next = [item].concat(arr);
						LList(next);
					case _: LNil;
				};

			case LSymbol("get"):
				if (items.length < 3) return LNil;
				var target = eval(items[1], env);
				var key = eval(items[2], env);
				return switch (target) {
					case LMap(pairs):
						for (p in pairs) {
							if (SexprUtils.equals(p.key, key)) return p.val;
						}
						LNil;
					case _: LNil;
				};

			case LSymbol("assoc"):
				if (items.length < 4) return LNil;
				var target = eval(items[1], env);
				var key = eval(items[2], env);
				var val = eval(items[3], env);
				return switch (target) {
					case LMap(pairs):
						var nextPairs = pairs.copy();
						var found = false;
						for (idx in 0...nextPairs.length) {
							if (SexprUtils.equals(nextPairs[idx].key, key)) {
								nextPairs[idx] = {key: key, val: val};
								found = true;
								break;
							}
						}
						if (!found) nextPairs.push({key: key, val: val});
						LMap(nextPairs);
					case _: LNil;
				};

			case LSymbol("count"):
				if (items.length < 2) return LInt(0);
				var target = eval(items[1], env);
				var len = switch (target) {
					case LList(arr), LVector(arr): arr.length;
					case LMap(pairs): pairs.length;
					case LString(s): s.length;
					case _: 0;
				};
				return LInt(len);

			case LSymbol("map"):
				if (items.length < 3) return LVector([]);
				var fnExpr = eval(items[1], env);
				var coll = eval(items[2], env);
				var arr = switch (coll) {
					case LVector(a), LList(a): a;
					case _: [];
				};
				var res:Array<Sexpr> = [];
				for (el in arr) {
					res.push(invokeClosure(fnExpr, [el], env));
				}
				return LVector(res);

			case LSymbol("filter"):
				if (items.length < 3) return LVector([]);
				var fnExpr = eval(items[1], env);
				var coll = eval(items[2], env);
				var arr = switch (coll) {
					case LVector(a), LList(a): a;
					case _: [];
				};
				var res:Array<Sexpr> = [];
				for (el in arr) {
					var condVal = invokeClosure(fnExpr, [el], env);
					var isTrue = switch (condVal) {
						case LBool(b): b;
						case LNil: false;
						case _: true;
					};
					if (isTrue) res.push(el);
				}
				return LVector(res);

			case LSymbol("reduce"):
				if (items.length < 4) return LNil;
				var fnExpr = eval(items[1], env);
				var acc = eval(items[2], env);
				var coll = eval(items[3], env);
				var arr = switch (coll) {
					case LVector(a), LList(a): a;
					case _: [];
				};
				for (el in arr) {
					acc = invokeClosure(fnExpr, [acc, el], env);
				}
				return acc;

			case _:
				var evaluatedHead = eval(head, env);
				switch (evaluatedHead) {
					case LClosure(_, _, _):
						var args:Array<Sexpr> = [];
						for (i in 1...items.length) {
							args.push(eval(items[i], env));
						}
						return invokeClosure(evaluatedHead, args, env);
					case _:
						var evaluatedItems = items.map(e -> eval(e, env));
						return LList(evaluatedItems);
				}
		}
	}

	public static function evalSyntaxQuote(expr:Sexpr, env:Env):Sexpr {
		return switch (expr) {
			case LList(items) if (items.length > 1 && SexprUtils.equals(items[0], LSymbol("unquote"))):
				eval(items[1], env);
			case LList(items):
				LList(items.map(e -> evalSyntaxQuote(e, env)));
			case LVector(items):
				LVector(items.map(e -> evalSyntaxQuote(e, env)));
			case LMap(pairs):
				LMap(pairs.map(p -> {key: evalSyntaxQuote(p.key, env), val: evalSyntaxQuote(p.val, env)}));
			case _:
				expr;
		}
	}

	public static function invokeClosure(closure:Sexpr, args:Array<Sexpr>, currentEnv:Env):Sexpr {
		return switch (closure) {
			case LClosure(params, body, closureEnv):
				var callEnv = new Env(closureEnv);
				for (i in 0...params.length) {
					var argVal = i < args.length ? args[i] : LNil;
					callEnv.set(params[i], argVal);
				}
				var res:Sexpr = LNil;
				for (expr in body) {
					res = eval(expr, callEnv);
				}
				res;
			case _:
				LNil;
		}
	}

	public static function foldLedger(ledger:Sexpr):Sexpr {
		var statePairs:Array<{key:Sexpr, val:Sexpr}> = [];
		var events:Array<Sexpr> = switch (ledger) {
			case LVector(arr), LList(arr): arr;
			case _: [];
		};

		for (ev in events) {
			switch (ev) {
				case LMap(pairs):
					for (p in pairs) {
						var found = false;
						for (idx in 0...statePairs.length) {
							if (SexprUtils.equals(statePairs[idx].key, p.key)) {
								statePairs[idx] = {key: p.key, val: p.val};
								found = true;
								break;
							}
						}
						if (!found) statePairs.push({key: p.key, val: p.val});
					}
				case _:
			}
		}

		return LMap(statePairs);
	}
}
