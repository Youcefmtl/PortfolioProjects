-- Select data 

SELECT location, date, total_cases, new_cases, total_deaths, population
FROM PortfolioProject..CovidDeaths
ORDER BY 1,2


-- Looking at total cases vs total deaths

SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
ORDER BY 1,2

-- Looking at tolat cases vs population

SELECT location, date, total_cases, population, (total_cases/population)*100 AS PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
ORDER BY 1,2

-- Looking at countries with highest infection rate compared to population

SELECT location, MAX(total_cases) AS HighestInfectionCount, population,MAX((total_cases/population))*100 AS PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
GROUP BY LOCATION, POPULATION
ORDER BY PercentPopulationInfected DESC

-- Looking coutries with the highest count per population

SELECT location, MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
WHERE continent is not null
GROUP BY LOCATION
ORDER BY TotalDeathCount DESC  

-- Looking at total population vs vaccinations

SELECT A.continent, A.location, A.date, A.population, B.new_vaccinations, 
SUM(CAST(B.new_vaccinations AS INT)) OVER (PARTITION BY A.location ORDER BY A.location, A.date) AS RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths A
JOIN PortfolioProject..CovidVaccinations B
ON A.location = B.location
AND A.date = B.date
WHERE A.continent IS NOT NULL
ORDER BY 2,3

--Use CTE

WITH PopvsVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
AS
(
SELECT A.continent, A.location, A.date, A.population, B.new_vaccinations, 
SUM(CAST(B.new_vaccinations AS INT)) OVER (PARTITION BY A.location ORDER BY A.location, A.date) AS RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths A
JOIN PortfolioProject..CovidVaccinations B
ON A.location = B.location
AND A.date = B.date
WHERE A.continent IS NOT NULL
--ORDER BY 2,3
)
SELECT *, (RollingPeopleVaccinated/population)*100
FROM PopvsVac

-- TEMP Table
DROP TABLE IF EXISTS #PercentPopulationVacinated

CREATE TABLE #PercentPopulationVacinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
rollingPeopleVaccinated numeric

)

INSERT INTO #PercentPopulationVacinated
SELECT A.continent, A.location, A.date, A.population, B.new_vaccinations, 
SUM(CAST(B.new_vaccinations AS INT)) OVER (PARTITION BY A.location ORDER BY A.location, A.date) AS RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths A
JOIN PortfolioProject..CovidVaccinations B
ON A.location = B.location
AND A.date = B.date
WHERE A.continent IS NOT NULL
--ORDER BY 2,3

SELECT *, (RollingPeopleVaccinated/population)*100
FROM #PercentPopulationVacinated


-- Creating a view to store data for later visualizations

CREATE VIEW PercentPopulationVacinated AS
SELECT A.continent, A.location, A.date, A.population, B.new_vaccinations, 
SUM(CAST(B.new_vaccinations AS INT)) OVER (PARTITION BY A.location ORDER BY A.location, A.date) AS RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths A
JOIN PortfolioProject..CovidVaccinations B
ON A.location = B.location
AND A.date = B.date
WHERE A.continent IS NOT NULL
--ORDER BY 2,3


SELECT * FROM PercentPopulationVacinated