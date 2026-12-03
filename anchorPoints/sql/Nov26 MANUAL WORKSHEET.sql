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

select * from anchorChangeLog where characterId in ('8XDKW','8AMVM','8GPYE','8PXWD','7XZXK'
,'8AQKD','8RYYE','8E4AM','8JX5D','7PJ6J'
,'7WRPA','7BMW5','7AMWM','8M9NJ','7Y45Y'
,'8a4GK','7JXRV','8A6NQ','7VMXN') order by characterId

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


select top 100 * from anchorChangelog where characterId = '8Z4PR'
select top 100 * from rawCpData where characterId = '8Z4PR'

insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,spendReason,pointchange,notes,sourcefile,characterId)
	select playerName,email,getdate(),'C'
		,'Event 94 November 2026'
		,'extra Friday'
		,null
		,1
		,'2026.11.23 -- manual entry'
		,'manuall20261123'
		,characterId
		from rawCPData where characterId in ('8Z4PR')

select top 100 * from rawCpData where playerName like '%wells%'--8K4QA
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,spendReason,pointchange,notes,sourcefile,characterId)
	select playerName,email,getdate(),'C'
		,'Event 94 November 2026'
		,'special catchup'
		,null
		,8
		,'		MMTS anchor -1
fae ball -1 
dream carnival- 1
mwgrios anchor -1
leshianchor -1
snake queen/deroan dual anchor -1
ranes/ire’enil anchors- 2'
		,'manuall20261123'
		,characterId
		from rawCPData where characterId in ('8K4QA')

		--delete anchorChangeLog where id=3056
select top 100 * from anchorChangeLog where characterId='8K4QA'

anchorChangeLog order by 1--December

dec25-ttocs-2
jan26-myre-1
jan26-vein-2
feb26-6drag-1
apr26-hex-3
jul26-hex-3
sep26-hex-3
nov26-ap-1
nov26-ranes&irenil-2
nov26-anesen-2

delete anchorChangeLog where id=3058

insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,spendReason,pointchange,notes,sourcefile,characterId)
	select playerName,email,getdate(),'C'
		,'Event 94 November 2026'
		,'special catchup'
		,null
		,12
		,'dec25-ttocs-2
jan26-myre-1
jan26-vein-2
feb26-6drag-1
apr26-hex-3
jul26-hex-1
sep26-hex-1
nov26-ap-1
'
		,'manuall20261124'
		,characterId
		from rawCPData where characterId in ('8594Y')


select top 100 * from anchorChangelog where playerName like '%ramon%'

select top 100 * from anchorChangelog where playerName like '%adri%'--74DDY

delete anchorChangelog where id=3150
insert into anchorChangeLog (playerName,email,timestamp,eventType,eventName,timeSlot,spendReason,pointchange,notes,sourcefile,characterId)
	select playerName,email,getdate(),'C'
		,'Event 94 November 2026'
		,'manual'
		,null
		,2
		,'nov26-ap-2'
		,'manuall20261130'
		,characterId
		from rawCPData where characterId in ('74DDY')

		



