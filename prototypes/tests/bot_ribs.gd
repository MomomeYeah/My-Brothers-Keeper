extends RefCounted
func run(b, s) -> void:
	await b.wait(4.5)
	if b.part == "0": return
	if b.part == "1":                            # every arrangement, on paper: how many solve it?
		var good := []
		for c in 243:
			var r := []
			var n: int = c
			for i in 5: r.append([0, 1, -1][n % 3]); n /= 3
			if 5 - r.count(0) > 3: continue
			s.ribs = r
			if s.trace().ok: good.append(r)
		print("  solutions with three ribs: ", good)
		b.check(good.size() == 4, "four ways to solve it")
		s.ribs = [0, 0, 0, 0, 0]; b.check(not s.trace().ok, "not solved to begin with")
		return
	if b.part == "4":                            # straight to the table, for the winning pour
		for q in s.loose.duplicate(): s._take(q)
	else: await _gather(b, s)
	await b.go(1.9, -5); await b.go(0.3, -6.4)
	b.face(Vector3(0, 1.0, -8)); await b.wait(0.2); await b.shot("02_table")
	if b.part == "3":                            # aiming at each gap must reach that gap, from where people stand
		for w in [[0.0, -6.5], [0.5, -6.3], [-0.6, -6.5]]:
			await b.go(w[0], w[1])
			for i in 5:
				var had: Array = s.ribs.duplicate()
				await b.use(_at(s, i), "gap %d" % (i + 1)); b.check(s.ribs[i] != had[i], "gap %d answered" % (i + 1))
				await b.use(_at(s, i), "gap %d" % (i + 1)); b.check(s.ribs == had, "and undone")
		return
	await b.use(_at(s, 0), "gap 1")
	if b.part == "2":                            # a wrong answer first, then the same rib moved on
		await b.use(Vector3(1.5, 1.3, -6.6), "pour")
		await b.wait(6.0); b.face(Vector3(0, 0, -110)); await b.wait(0.4); await b.shot("03_wrong")
		await b.until(func(): return not s.flowing, 25, "it drains and can be tried again")
		b.check(not s.solved, "not solved"); b.check(s.hall.front > 60, "but the hall is brighter")
		return
	await b.use(_at(s, 2), "gap 3")
	await b.use(_at(s, 2), "gap 3 turned", 1, "alt")
	await b.use(_at(s, 3), "gap 4")
	b.check(s.ribs == [1, 0, -1, 1, 0], "ribs in place"); await b.wait(3)
	b.face(Vector3(0, -8, -200)); await b.wait(0.3); await b.shot("04_ribs")
	await b.go(0.3, -6.2); b.face(Vector3(0, 1.0, -8)); await b.wait(0.2); await b.shot("05_fitted")
	await b.use(Vector3(1.5, 1.3, -6.6), "pour")
	await b.wait(9.0); b.face(Vector3(0, -4, -170)); await b.wait(0.4); await b.shot("06_run")
	await b.until(func(): return s.solved, 30, "it reaches the bowl"); await b.shot("07_bowl")
	await b.go(0.3, -5); await b.go(3, -5); await b.go(4, -10); b.face(Vector3(0, 20, -200)); await b.wait(8.0); await b.shot("08_lit")
	await b.until(func(): return HUD._end.visible, 25, "end card")

func _gather(b, s) -> void:
	await b.go(0, -4); b.face(Vector3(0, 1.4, -14)); await b.shot("01_start")
	for q in s.loose.duplicate():
		var at: Vector3 = q.global_position
		await b.go(at.x * 0.68, at.z); await b.use(at + Vector3(0, 0.15, 0), "loose rib")
	b.check(s.held == 3, "three ribs held")

func _at(s, i: int) -> Vector3:
	return s.model.position + Vector3(0, s.high(i) - 4.0, s.Z0 - (i + 1) * s.STEP) * s.TINY
