-- V7 — 적합도 40~59점 등급 값을 앱(SuitabilityLabel.Neutral)과 같은 neutral 로 맞춘다 (BE #71, FE #500).
-- 등급 값: very_suitable(80~) | suitable(60~79) | neutral(40~59) | low(~39)
update suitability_score set label = 'neutral' where label = 'normal';
