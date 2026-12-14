extends RefCounted

static func deliver(lab):
	lab.open_puzzle(0)
	lab.board.add("H",0,Vector2.INF)

static func solve(d):
	d.open_level(0)
	finish(d)

static func finish(d):
	while not d.run_data().finished:
		for e in d.current().edges:
			d.attempt(e[0],e[1])
		d.proceed()
