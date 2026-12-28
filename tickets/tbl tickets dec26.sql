--C:\characterSheetReader\tickets\tbl tickets.sql
use tm
/*
rebuilds the ENTIRE tickets table
*/

--select top 100 * from sys.tables order by create_date desc--rawCpData
--select * from eventsWithDates order by 2 desc--delete eventsWithDates where eventName='Event 94 December 2026'
declare @eventName nvarchar(255)='Event 95 December 2026'
if not exists (select null from eventsWithDates ed where eventName='Event 95 December 2026')
	insert into eventsWithDates select 'Event 95 December 2026','2026.12.11'

drop table if exists tickets
create table tickets (eventName nvarchar(50) not null
	,eventDate date not null
	,rawPlayerName nvarchar(255)
	,playerName nvarchar(255)
	,ticketType nvarchar(50) 
	,insertDate datetime not null default getdate()
	)


drop table if exists #allRawTickets
create table #allRawTickets (
	id int identity(1,1) not null primary key clustered
	,eventName nvarchar(255) not null
	,eventDate date not null
	,fn nvarchar(255), ln nvarchar(255), ticketType nvarchar(255), rawPlayerName nvarchar(255)
	,matchedPlayerName nvarchar(255)
	)

--select top 100 * from eventsWithDates order by 2 desc
--insert into eventsWithDates select 'Event 87 December 2025','2025.12.01'

drop table if exists #bi
create table #bi (fn nvarchar(255), ln nvarchar(255), ticketType nvarchar(255), rawPlayerName nvarchar(255))
bulk insert #bi from 'C:\characterSheetReader\tickets\mar25.tsv' with(datafiletype='char')
insert into #allRawTickets (eventName,eventDate,fn,ln,ticketType,rawPlayerName)
	select eventName,eventDate,fn,ln,ticketType,rawPlayerName from #bi b
		join eventsWithDates e on e.eventName='Event 83 March 2025'
truncate table #bi
bulk insert #bi from 'C:\characterSheetReader\tickets\apr25.tsv' with(datafiletype='char')
insert into #allRawTickets (eventName,eventDate,fn,ln,ticketType,rawPlayerName)
	select eventName,eventDate,fn,ln,ticketType,rawPlayerName from #bi b
		join eventsWithDates e on e.eventName='Event 84 April 2025'
truncate table #bi
bulk insert #bi from 'C:\characterSheetReader\tickets\aug25.tsv' with(datafiletype='char')
insert into #allRawTickets (eventName,eventDate,fn,ln,ticketType,rawPlayerName)
	select eventName,eventDate,fn,ln,ticketType,rawPlayerName from #bi b
		join eventsWithDates e on e.eventName='Event 85 August 2025'
truncate table #bi
bulk insert #bi from 'C:\characterSheetReader\tickets\sep25.tsv' with(datafiletype='char')
insert into #allRawTickets (eventName,eventDate,fn,ln,ticketType,rawPlayerName)
	select eventName,eventDate,fn,ln,ticketType,rawPlayerName from #bi b
		join eventsWithDates e on e.eventName='Event 86 September 2025'
truncate table #bi
bulk insert #bi from 'C:\characterSheetReader\tickets\dec25.tsv' with(datafiletype='char')
insert into #allRawTickets (eventName,eventDate,fn,ln,ticketType,rawPlayerName)
	select eventName,eventDate,fn,ln,ticketType,rawPlayerName from #bi b
		join eventsWithDates e on e.eventName='Event 87 December 2025'
truncate table #bi
bulk insert #bi from 'C:\characterSheetReader\tickets\jan26.tsv' with(datafiletype='char')
insert into #allRawTickets (eventName,eventDate,fn,ln,ticketType,rawPlayerName)
	select eventName,eventDate,fn,ln,ticketType,rawPlayerName from #bi b
		join eventsWithDates e on e.eventName='Event 88 January 2026'
truncate table #bi
bulk insert #bi from 'C:\characterSheetReader\tickets\feb26.tsv' with(datafiletype='char')
insert into #allRawTickets (eventName,eventDate,fn,ln,ticketType,rawPlayerName)
	select eventName,eventDate,fn,ln,ticketType,rawPlayerName from #bi b
		join eventsWithDates e on e.eventName='Event 89 February 2026'
truncate table #bi
bulk insert #bi from 'C:\characterSheetReader\tickets\apr26.tsv' with(datafiletype='char')
insert into #allRawTickets (eventName,eventDate,fn,ln,ticketType,rawPlayerName)
	select eventName,eventDate,fn,ln,ticketType,rawPlayerName from #bi b
		join eventsWithDates e on e.eventName='Event 90 April 2026'

truncate table #bi
bulk insert #bi from 'C:\characterSheetReader\tickets\nov26.tsv' with(datafiletype='char')
insert into #allRawTickets (eventName,eventDate,fn,ln,ticketType,rawPlayerName)
	select eventName,eventDate,fn,ln,ticketType,rawPlayerName from #bi b
		join eventsWithDates e on e.eventName='Event 94 November 2026'

truncate table #bi
bulk insert #bi from 'C:\characterSheetReader\tickets\dec26.tsv' with(datafiletype='char')
insert into #allRawTickets (eventName,eventDate,fn,ln,ticketType,rawPlayerName)
	select eventName,eventDate,fn,ln,ticketType,rawPlayerName from #bi b
		join eventsWithDates e on e.eventName='Event 95 December 2026'

--select distinct rawPlayerName from #allRawTickets b where not exists (select null from rawCpData c where c.playerName=b.rawPlayerName)--216 that don't match sheets exactly
update a
	set a.matchedPlayerName=r.playerName
	from #allRawTickets a join rawCpData r on r.playerName=a.rawPlayerName
		where ticketType not like '%FAMILY%'
--select distinct rawPlayerName from #allRawTickets b where matchedPlayerName is null and ticketType not like '%FAMILY%'
--attempt to match via splitting the name
drop table if exists #namesFromSheets
;with cte as (select distinct ltrim(rtrim(playerName)) playerName from rawCPData)
	select playerName
		,case when playerName like '% %' then left(playerName,patindex('% %',playerName)-1) else playerName end fn
		,case when playerName like '% %' then substring(playerName,patindex('% %',playerName)+1,255) else '' end ln
		into #namesFromSheets
		from cte


update a
	set a.matchedPlayerName=n.playerName
	from #allRawTickets a join #namesFromSheets n on n.fn=a.fn and n.ln=a.ln
	where a.matchedPlayerName is null and ticketType not like '%FAMILY%'
--then loop down through to first initial
declare @len int=5
while @len>2
	begin
	update a
		set a.matchedPlayerName=n.playerName
		from #allRawTickets a join #namesFromSheets n on left(n.fn,@len)=left(a.fn,@len) and n.ln=a.ln
		where a.matchedPlayerName is null  and ticketType not like '%FAMILY%'
	set @len=@len-1
	end

--select distinct rawPlayerName from #allRawTickets b where matchedPlayerName is null and ticketType not like '%FAMILY%'--70

insert into tickets (eventName,eventDate,rawPlayerName,playerName,ticketType)
	select eventName,eventDate,rawPlayerName,isnull(matchedPlayerName,rawPlayerName),ticketType from #allRawTickets
		where ticketType<>'Ticket type'
	
	
select eventName,count(*) from tickets	
	where ticketType not like '%advo%'--
	and ticketType not like '%partial%'
	and ticketType not like '%new player%'
	and ticketType not like '%alt%'
	and ticketType not like '%all day sat%'
	group by eventName order by 1 desc


eventName                                          
-------------------------------------------------- -----------
EEvent 95 December 2026	194
Event 94 November 2026	198
Event 90 April 2026	193

select ticketType,count(*) from tickets where eventName='Event 95 December 2026'--536
	group by ticketTYpe


select ticketType,count(*) from tickets where eventName='Event 95 December 2026'--536
	and ticketType not like '%advo%'--366
	and ticketType not like '%partial%'
	and ticketType not like '%new player%'
	and ticketType not like '%alt%'
	and ticketType not like '%all day sat%'--396 full event tickets
	group by ticketTYpe

Full Event: NPC Friday 10pm-2am	39
Full Event: NPC Friday 8pm-12am	40
Full Event: NPC Saturday 10pm-2am	12
Full Event: NPC Saturday 12pm-4pm	25
Full Event: NPC Saturday 4pm-8pm	25
Full Event: NPC Saturday 6pm-10pm	20
Full Event: NPC Saturday 8am-12pm	13
Full Event: NPC Saturday 8pm-12am	20

drop table if exists #tickets_with_characterId
select t.*
	into #tickets_with_characterId
	from tickets t
		join rawCpData r 


--look for Saturday tickets and New Players
;with t as (
select * from tickets where eventName='Event 95 December 2026'--536
	and (ticketType like '%**ALL DAY SATURDAY (Saturday 8am-Game End)%' or ticketType like '%**NEW PLAYER Ticket%') )
	,a as (select * from anchorChangeLog where eventName='Event 95 December 2026' and eventType='C')
select dbo.clr_LevenshteinDistance(t.playerName,a.playerName) dist,t.*,a.playerName playerNameAnchor
	from t join a on left(a.playerName,1)=left(t.playerName,1)
	order by 1
	--looks good
	

--look for AP conflicts on full tickets

;with t as (
select * from tickets where eventName='Event 95 December 2026'--
	 and ticketType not like '%advo%'--
	and ticketType not like '%partial%'
	and ticketType not like '%new player%'
	and ticketType not like '%alt%'
	and ticketType not like '%all day sat%')
	,a as (select * from anchorChangeLog where eventName='Event 95 December 2026' and eventType='C')
select dbo.clr_LevenshteinDistance(t.playerName,a.playerName) dist,t.*,a.playerName playerNameAnchor,a.timeslot
	from t join a on left(a.playerName,1)=left(t.playerName,1)
	order by 1
	--looks good

	Logan Smith	Logan Smith	Full Event: NPC Saturday 6pm-10pm	2026-12-08 10:31:53.620	Logan Smith	Saturday Night (12/12), 7:30pm, 1 AP

Logan Smith --shows on sheet as ticket for Full Event: NPC Saturday 6pm- 10pm
-----------------
select top 100 * from anchorChangeLog where playerName like '%logan%'
update a	
	set a.pointChange=0,notes='2026.12.08--pre-reg npc sheet is for Full Event: NPC Saturday 6pm- 10pm'
	from anchorChangeLog a where id=3129