use tm

select top 100 * from anchorChangelog where playerName like '%Raines%'

update a
	set pointChange=0, notes='canceled 2026.12.01'
	from anchorChangeLog a where id=3122
