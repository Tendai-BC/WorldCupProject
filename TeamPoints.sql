CREATE FUNCTION dbo.GetTeamPoints (@TeamID INT)
RETURNS INT
AS
BEGIN
	DECLARE @Points INT;

	SELECT @Points = COALESCE(SUM(
		CASE
--Win: 3 points
			WHEN (m.Team1ID = @TeamID AND m.Team1Score > m.Team2Score)
				OR (m.Team2ID = @TeamID AND m.Team2Score > m.Team1Score)
			THEN 3

--Draw: 1 point
			WHEN m.Team1Score = m.Team2Score
			THEN 1

--Loss: 0 points
			ELSE 0
		END
), 0) --Default 0 if the team has no results

	FROM Matches m
	WHERE (m.Team1ID = @TeamID OR m.Team2ID = @TeamID) --Only matches involving this team
		AND m.Team1Score IS NOT NULL --Exclude unplayed matches
		AND m.Team2Score IS NOT NULL
		--Only count group matches, not knockout rounds (Quarter Finals, Semi Finals etc)
		AND (m.TournamentStage = 'Group' OR m.TournamentStage = 'Opening');

	RETURN @Points;
END;

