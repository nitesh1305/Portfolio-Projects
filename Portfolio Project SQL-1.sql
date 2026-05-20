Select *
from [Portfolio Project]..Deaths
where continent is not null
order by 3,4

--Select *
--from [Portfolio Project]..Vaccinations
--order by 3,4

--select data that we are going to be using

Select Location, date, total_cases,new_cases, total_deaths, population
from [Portfolio Project]..Deaths
where continent is not null
order by 1,2

--Looking at Total cases vs Total deaths
-- Shows likelihood of dying if you contract covid in your country

Select Location, date, total_cases,total_deaths, (total_deaths/total_cases)*100 as [Death Percentage]
from [Portfolio Project]..Deaths
where location like '%states%'
and continent is not null
order by 1,2

--Looking at total cases vs population

Select Location, date, Population, total_cases, (total_cases/population)*100 as [Percent Population Infected]
from [Portfolio Project]..Deaths
--where location like '%states%'
order by 1,2

-- Looking at countries with highest infection rate compared to population

Select Location, Population, Max(total_cases) as [Highest Infection Count], Max((total_cases/population))*100 as [Percentage Population Infected]
from [Portfolio Project]..Deaths
--where location like '%states%'
Group by Location, Population
order by [Percentage Population Infected] desc

--Showing Countries with highest death count per population

Select Location, MAX(cast(Total_deaths as int)) as [Total Death Count]
from [Portfolio Project]..Deaths
--where location like '%states%'
where continent is not null
Group by Location
order by [Total Death Count] desc


--let's break things down by continent

Select continent, MAX(cast(Total_deaths as int)) as [Total Death Count]
from [Portfolio Project]..Deaths
--where location like '%states%'
where continent is not null
Group by continent
order by [Total Death Count] desc


--showing the continent with the highest death count per population

Select continent, MAX(cast(Total_deaths as int)) as [Total Death Count]
from [Portfolio Project]..Deaths
--where location like '%states%'
where continent is not null
Group by continent
order by [Total Death Count] desc


--Global Numbers

Select sum(new_cases) as [Total cases] , sum(cast(new_deaths as int)) as [Total Deaths], sum(cast(new_deaths as int))/sum(new_cases)*100 as [Death Percentage]
from [Portfolio Project]..Deaths
--where location like '%states%'
where continent is not null
--group by date
order by 1,2

--looking at total population vs vaccinations


Select dea.continent, dea.location, dea.population, vac.new_vaccinations
, sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location,
dea.Date) as [Rolling People Vaccinated]
--, ([Rolling People Vaccinated]/population)*100
from [Portfolio Project]..Deaths dea
join [Portfolio Project]..Vaccinations vac
     on Dea.location = Vac.location
     and Dea.date = Vac.date
where dea.continent is not null
order by 2,3

--USE CTE

with PopvsVac (Continenet, Date, Population, New_Vaccinations, [Rolling People Vaccinated])
as
(
Select dea.continent, dea.location, dea.population, vac.new_vaccinations
, sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location,
dea.Date) as [Rolling People Vaccinated]
--, ([Rolling People Vaccinated]/population)*100
from [Portfolio Project]..Deaths dea
join [Portfolio Project]..Vaccinations vac
     on Dea.location = Vac.location
     and Dea.date = Vac.date
where dea.continent is not null
--order by 2,3
)
select *, ([Rolling People Vaccinated]/population)*100
from PopvsVac

--Temp Table


Drop table if exists #PercentPopulationVaccinated
create table #PercentPopulationVaccinated
(
Continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
New_vaccinations numeric,
[Rolling People Vaccinated] numeric
)

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location,
dea.Date) as [Rolling People Vaccinated]
--, ([Rolling People Vaccinated]/population)*100
from [Portfolio Project]..Deaths dea
join [Portfolio Project]..Vaccinations vac
     on Dea.location = Vac.location
     and Dea.date = Vac.date
--where dea.continent is not null
--order by 2,3

select *,([Rolling People Vaccinated]/population)*100
From #PercentPopulationVaccinated

--creating view to store data for later visualizations

create view PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location,
dea.Date) as [Rolling People Vaccinated]
--, ([Rolling People Vaccinated]/population)*100
from [Portfolio Project]..Deaths dea
join [Portfolio Project]..Vaccinations vac
     on Dea.location = Vac.location
     and Dea.date = Vac.date
where dea.continent is not null
--order by 2,3

DROP VIEW IF EXISTS PercentPopulationVaccinated
GO

CREATE VIEW PercentPopulationVaccinated AS

SELECT
dea.continent,
dea.location,
dea.date,
dea.population,
vac.new_vaccinations,

SUM(CAST(vac.new_vaccinations AS bigint))
OVER
(
PARTITION BY dea.location
ORDER BY dea.date
)

AS [Rolling People Vaccinated]

FROM [Portfolio Project]..Deaths dea

JOIN [Portfolio Project]..Vaccinations vac

ON dea.location = vac.location
AND dea.date = vac.date

WHERE dea.continent IS NOT NULL
GO

SELECT *
FROM PercentPopulationVaccinated

SELECT name
FROM sys.views
WHERE name = 'PercentPopulationVaccinated'