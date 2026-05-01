-- Add image_url column if it doesn't exist
ALTER TABLE events ADD COLUMN IF NOT EXISTS image_url VARCHAR(255);

-- Update existing events with beautiful images from Unsplash

-- Code Sprint 2025 - Coding/Programming image
UPDATE events
SET image_url = 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=800'
WHERE event_name = 'Code Sprint 2025';

-- Dance Competition - Dance performance image
UPDATE events
SET image_url = 'https://media.istockphoto.com/id/668197150/photo/a-woman-dancing-tango.jpg?s=1024x1024&w=is&k=20&c=koDjSslaC9smvMVaMLHeUfxDJxMaaNXqIVGx3kV2EQQ='
WHERE event_name = 'Dance Competition';

-- AI/ML Workshop - AI/Technology image
UPDATE events
SET image_url = 'https://media.istockphoto.com/id/1515913422/photo/a-data-analyst-using-technology-ai-for-working-tool-for-data-analysis-chatbot-chat-with-ai.jpg?s=1024x1024&w=is&k=20&c=1Gp42CNED2rctVjUgHazI_2YmauuP0zb6RYuGRacwaY='
WHERE event_name = 'AI/ML Workshop';

-- Hackathon 2024 - Team working/collaboration image
UPDATE events
SET image_url = 'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?w=800'
WHERE event_name = 'Hackathon 2025';

-- Web Dev Bootcamp - Web development image
UPDATE events
SET image_url = 'https://images.unsplash.com/photo-1593720213428-28a5b9e94613?w=800'
WHERE event_name = 'Web Dev Bootcamp';

-- Verify the updates
SELECT id, event_name, category, image_url FROM events;