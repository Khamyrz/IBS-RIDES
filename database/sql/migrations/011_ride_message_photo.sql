USE `ibs-rides`;

-- Chat attachments. A message is now text, a photo, or both, so body is sent as
-- an empty string when the photo carries the whole message.
ALTER TABLE ride_messages
  ADD COLUMN photo_path VARCHAR(255) NULL AFTER body;
