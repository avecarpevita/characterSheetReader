use tm

select top 100 * from anchorChangelog where playerName like '%rubel%'

update a
	set pointChange=0, notes='canceled 2026.11.11'
	from anchorChangeLog a where id=3012


select top 100 * from anchorChangelog where playerName like '%cormac%'

update a
	set pointChange=0, notes='canceled 2026.11.12'
	from anchorChangeLog a where id in (2781,2978)

select top 100 * from anchorChangelog where playerName like '%RJ%'

update a
	set pointChange=0, notes='no show 2026.11.14, role-called twice, no response'
	from anchorChangeLog a where id in (2772)

select top 100 * from rawCPData where playerName like '%Miriam%'
select top 100 * from anchorChangelog where playerName like '%Miriam%'

select top 100 * from anchorChangeLog order by 1 desc

insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointChange,notes,sourcefile,characterId)
	select playerName,email,getdate(),'C'
		,'Event 94 November 2026'
		,'manual'
		,1
		,'2026.11.17 -- manual request from Connor'
		,'manuall20261117'
		,characterId
		from rawCPData where characterId='8ED9M'

select top 100 * from rawCPData where  PlayerName like '%piz%'--8XDKW
select top 100 * from rawCPData where  PlayerName like '%dylan%'--8AMVM
select top 100 * from rawCPData where  PlayerName like '%julian%'--8GPYE
select top 100 * from rawCPData where  PlayerName like '%togo%'--8PXWD
select top 100 * from rawCPData where  PlayerName like '%west%'--7XZXK

select top 100 * from rawCpData where characterId in ('8XDKW','8AMVM','8GPYE','8PXWD','7XZXK'
,'8AQKD','8RYYE','8E4AM','8JX5D','7PJ6J'
,'7WRPA','7BMW5','7AMWM','8M9NJ','7Y45Y'
,'8a4GK','7JXRV','8A6NQ','7VMXN')

insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,pointChange,notes,sourcefile,characterId)
	select playerName,email,getdate(),'C'
		,'Event 94 November 2026'
		,'extra Friday'
		,1
		,'2026.11.17 -- manual entry'
		,'manuall20261117'
		,characterId
		from rawCPData where characterId in ('8XDKW','8AMVM','8GPYE','8PXWD','7XZXK'
,'8AQKD','8RYYE','8E4AM','8JX5D','7PJ6J'
,'7WRPA','7BMW5','7AMWM','8M9NJ','7Y45Y'
,'8a4GK','7JXRV','8A6NQ','7VMXN')

--substract for the anchor point mod
select top 100 * from anchorChangeLog where playerName like '%deal%'--7V6XB

update a	
	set characterId='7V6XB'
	from anchorChangeLog a where playerName like '%jason deal%'


select top 100 * from anchorChangeLog where playerName like '%mcar%'--8J6WX
select top 100 * from anchorChangeLog where playerName like '%for%'--8NQDP
select top 100 * from anchorChangeLog where playerName like '%duff%'--8QV4A
select top 100 * from anchorChangeLog where playerName like '%justen%'--8K49R
select top 100 * from anchorChangeLog where playerName like '%corin%'--8YQPE

select * from rawCPData where characterId in ('7V6XB','8J6WX','8NQDP','8QV4A','8K49R','8YQPE')

insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,spendReason,pointchange,notes,sourcefile,characterId)
	select playerName,email,getdatE(),'S'
		,'Event 94 November 2026'
		,'AP Mod'
		,'AP Mod'
		,-5
		,null,'manual 20261117',characterId
		from rawCPData where characterId in ('7V6XB','8J6WX','8NQDP','8QV4A','8K49R','8YQPE')



exec buildAnchorPointSheet