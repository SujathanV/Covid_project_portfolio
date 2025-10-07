-- select * from covid_death;

-- select * from covid_death
-- where continent is not null
-- order by location, date;

-- select data we are going to use it

select location, date, total_cases, total_deaths, population
from covid_death
order by location, date;


-- Looking at Total_cases vs Total_deaths
-- Shows likelihood of dying if you contract covid in your country
 
select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from covid_death
where location like "%india%"
order by location, date;

-- Looking at Total_cases vs population
-- Showing what percentage of population got covid
 
select location, date, total_cases, population, (total_cases/population)*100 as DeathPercentage
from covid_death
where location like "%india%" 
order by location, date;

-- Looking at Most infected population

select location, population, max(total_cases) as HighestInfectionCount, max((total_cases/population))* 100 as PercentPopulationInfected
from covid_death
group by location, population
order by PercentPopulationInfected desc;

-- Looking at Most death Location per population 

select location, max(total_deaths) as TotalDeathCount,
avg(location) as location,
count(total_deaths) as DeathRecordCount
from covid_death
where continent is not null
group by location
order by TotalDeathCount desc,DeathRecordCount desc;

-- Showing continents with the highest death count per population 

select continent, max(total_deaths) as TotalDeathCount
from covid_death
where continent is not null
group by continent
order by TotalDeathCount desc;

-- Global numbers

select 
sum(new_cases) as TotalCases,
sum(new_deaths) as TotalDeaths,
(sum(new_deaths) / sum(new_cases))*100 as DeathPercentage
from covid_death
where continent is not null
-- group by date 
order by date;

-- Looking at Total population vs Vaccinations

SELECT 
    dea.continent, 
    dea.location, 
    dea.date, 
    dea.population, 
    vac.new_vaccinations,
    SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeoplevaccinations,
    (SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.date) / dea.population) * 100 AS RollingVaccinationPercent
FROM covid_death dea
LEFT JOIN covid_vaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL 
  AND dea.continent <> ''
ORDER BY dea.continent, dea.location, dea.date;


select *
from covid_death as dea
join covid_vaccinations as vac
on dea.location = vac.location
and dea.date = vac.date;

select count(*) from covid_vaccinations;

-- USE CTE

WITH PopVSVac AS (
    SELECT 
        dea.continent, 
        dea.location, 
        dea.date, 
        dea.population, 
        vac.new_vaccinations,
        SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeoplevaccinations
    FROM covid_death dea
    LEFT JOIN covid_vaccinations vac
        ON dea.location = vac.location
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL 
      AND dea.continent <> ''
)
SELECT * 
FROM PopVSVac
ORDER BY continent, location, date;


-- creating of Temp table

CREATE TEMPORARY TABLE PercentPopulationVaccinated (
    Continent VARCHAR(255),
    Location VARCHAR(255),
    Date DATETIME,
    Population DOUBLE,
    New_vaccinations DOUBLE,
    RollingPeopleVaccinated DOUBLE
);

INSERT INTO PercentPopulationVaccinated (Continent, Location, Date, Population, New_vaccinations, RollingPeopleVaccinated)
SELECT 
    dea.continent, 
    dea.location, 
    dea.date, 
    dea.population, 
    vac.new_vaccinations,
    SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated
FROM covid_death dea
LEFT JOIN covid_vaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL 
  AND dea.continent <> '';

SELECT 
    Continent,
    Location,
    Date,
    Population,
    New_vaccinations,
    RollingPeopleVaccinated,
    (RollingPeopleVaccinated / Population) * 100 AS PercentPopulationVaccinated
FROM PercentPopulationVaccinated
ORDER BY Continent, Location, Date;

-- Creating a view to store data for later visualizations

create view PercentPopulationVaccinated as
SELECT 
    dea.continent, 
    dea.location, 
    dea.date, 
    dea.population, 
    vac.new_vaccinations,
    SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated
FROM covid_death dea
LEFT JOIN covid_vaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL 
  AND dea.continent <> '';
 

