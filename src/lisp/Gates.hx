package lisp;

import lisp.Sexpr;

class Gates {
	public static function validate(ast:Sexpr):Sexpr {
		var errors:Array<Sexpr> = [];

		switch (ast) {
			case LNil:
				errors.push(LMap([
					{key: LKeyword("path"), val: LString("root")},
					{key: LKeyword("msg"), val: LString("AST cannot be nil")}
				]));

			case LList(items):
				if (items.length == 0) {
					errors.push(LMap([
						{key: LKeyword("path"), val: LString("root")},
						{key: LKeyword("msg"), val: LString("Empty expression list")}
					]));
				}

			case LMap(pairs):
				for (idx in 0...pairs.length) {
					var p = pairs[idx];
					switch (p.key) {
						case LKeyword(_), LString(_):
						case _:
							errors.push(LMap([
								{key: LKeyword("path"), val: LString('pairs[$idx].key')},
								{key: LKeyword("msg"), val: LString("Map keys must be keywords or strings")}
							]));
					}
				}

			case _:
		}

		if (errors.length == 0) {
			return LMap([{key: LKeyword("ok"), val: LBool(true)}]);
		} else {
			return LMap([
				{key: LKeyword("ok"), val: LBool(false)},
				{key: LKeyword("errors"), val: LVector(errors)}
			]);
		}
	}
}
