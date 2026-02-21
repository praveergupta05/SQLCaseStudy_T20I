select * from T20I

--Q1 identify matches played between 2 specific teams in 20204 and their results

select * from T20I
where ((Team1 = 'India' and Team2 = 'South Africa') or (Team1 = 'South Africa' and Team2 = 'India'))
and YEAR(matchdate) = 2024

--Q2 Find the team with the highest number of wins in 2024 and the total matches it won

select top 1 winner,count(winner) [Total wins]
from (select * from T20I
where YEAR(matchdate) = 2024) i
group by winner
order by count(winner) desc

--Q3 Rank the teams based on total wins in 2024

select *,dense_rank() over(order by total_wins desc) [Rank] from
(select winner,count(*) [Total_wins]
from T20I
where Year(matchdate) = 2024 and winner not in ('tied','no result')	
group by winner) j

--Q4 which team has the highest avg winning margin(in runs)	and what was the avg margin

select * from T20I

with CTE as (
select *,cast(substring(margin,1,charindex(' ',margin)-1) as int) as test from T20I
where margin like '%runs'
)

select Top 1 winner,AVG(test) as [Avg Margin] from CTE
group by winner
order by [Avg Margin] desc

--Q5 list all matches where winning margin was greater than the avg margin across all matches

select * from T20I

with CTE as (
select Avg(cast(substring(margin,1,charindex(' ',margin)-1) as int)) as test from T20I
where margin like '%runs'
)

select * from T20I T join CTE A on 1=1
where T.margin like '%runs' 
and cast(substring(margin,1,charindex(' ',margin)-1) as int) > A.test

--Q6 find the team with the most wins when chasing a target (wins by wickets)

select * from T20I


select * from (select winner,count(*) [no of wins],rank() over(order by count(*) desc) [rank] from T20I
where margin like '%wickets'
group by winner) i
where rank = 1


--Q7 head to head record between two selected teams (England & Australia)

select winner,count(*) [No of Matches] from T20I
where (Team1 = 'England' and Team2 = 'Australia') or (Team2 = 'England' and Team1 = 'Australia')
group by winner

--Q8 Identify the month in 2024 with the highest no of T20I matches played

select Top 1 datename(month,matchdate) [Month],count(*) [No of matches] from T20I
where YEAR(matchdate) = 2024
group by datename(month,matchdate)
order by [No of matches] desc


--Q9 For each team, find how many matches they played in 2024 and their win percentage

select * from T20I

with CTE as (
	select Team1 as [TM],count(*) [No_of_matches]
	from T20I
	where year(matchdate) = 2024
	group by Team1

	union all

	select Team2 as [TM],count(*) [No_of_matches]
	from T20I
	where year(matchdate) = 2024
	group by Team2
)

select a.TM,a.matches,b.wins,cast(cast(b.wins*100 as decimal(10,2))/a.matches as decimal(10,2)) 
as [win percen]
from (
	select TM,SUM(No_of_matches) as [matches] 
	from CTE
	group by TM) a 
left join 

(	select winner,count(*) [wins] 
	from T20I
	where YEAR(matchdate) = 2024 and winner not in ('tied','no result')
	group by winner) b 
on a.TM = b.winner


--Q10 Identify the most successful team at each ground (team with most wins per ground)

with CTE as
(
select ground,winner,wins,rank() over(partition by ground order by wins desc) as rk
from (
		select Ground,Winner,count(*) as [wins] 
		from T20I
		where winner not in ('tied','no result')
		group by Ground,winner
	) t
)

select ground,winner,wins from CTE
where rk = 1





