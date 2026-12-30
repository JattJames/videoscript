-- Seed data for categories, subcategories, and tags so you can browse videos.
-- Run this after the main schema (videos.sql). Run once on a fresh DB.
-- To re-run: TRUNCATE subcategories; TRUNCATE tagging; DELETE FROM categories;
-- Then run this file again.
-- Database: videos (MySQL)

SET NAMES utf8;

-- =============================================================================
-- CATEGORIES (sidebar and category browse)
-- =============================================================================
INSERT INTO `categories` (`catname`, `catdesc`, `active`) VALUES
('Music', 'Music videos, songs, and performances', 'Yes'),
('Comedy', 'Funny clips, stand-up, and sketches', 'Yes'),
('Sports', 'Sports highlights, fitness, and games', 'Yes'),
('Gaming', 'Video games, walkthroughs, and esports', 'Yes'),
('Education', 'Tutorials, courses, and learning', 'Yes'),
('Howto & Style', 'How-to guides and lifestyle', 'Yes'),
('Science & Technology', 'Tech reviews, science, and coding', 'Yes'),
('News & Politics', 'News and political coverage', 'Yes'),
('Entertainment', 'Movies, TV, and celebrity', 'Yes'),
('People & Blogs', 'Vlogs and personal channels', 'Yes'),
('Film & Animation', 'Short films and animation', 'Yes'),
('Travel & Events', 'Travel vlogs and events', 'Yes'),
('Autos & Vehicles', 'Cars, bikes, and vehicles', 'Yes'),
('Pets & Animals', 'Animals and pet content', 'Yes'),
('Nonprofits & Activism', 'Causes and activism', 'Yes');

-- =============================================================================
-- SUBCATEGORIES (shown when a category is selected; scalar subquery avoids UNION+LIMIT)
-- =============================================================================
INSERT INTO `subcategories` (`catID`, `subcatDesc`, `status`) VALUES
((SELECT catID FROM categories WHERE catname = 'Music' LIMIT 1), 'Rock', '1'),
((SELECT catID FROM categories WHERE catname = 'Music' LIMIT 1), 'Pop', '1'),
((SELECT catID FROM categories WHERE catname = 'Music' LIMIT 1), 'Hip Hop', '1'),
((SELECT catID FROM categories WHERE catname = 'Music' LIMIT 1), 'Classical', '1'),
((SELECT catID FROM categories WHERE catname = 'Music' LIMIT 1), 'Electronic Dance', '1'),
((SELECT catID FROM categories WHERE catname = 'Music' LIMIT 1), 'Acoustic', '1'),
((SELECT catID FROM categories WHERE catname = 'Comedy' LIMIT 1), 'Stand Up', '1'),
((SELECT catID FROM categories WHERE catname = 'Comedy' LIMIT 1), 'Sketch Comedy', '1'),
((SELECT catID FROM categories WHERE catname = 'Comedy' LIMIT 1), 'Parody', '1'),
((SELECT catID FROM categories WHERE catname = 'Comedy' LIMIT 1), 'Pranks', '1'),
((SELECT catID FROM categories WHERE catname = 'Sports' LIMIT 1), 'Soccer', '1'),
((SELECT catID FROM categories WHERE catname = 'Sports' LIMIT 1), 'Basketball', '1'),
((SELECT catID FROM categories WHERE catname = 'Sports' LIMIT 1), 'Fitness', '1'),
((SELECT catID FROM categories WHERE catname = 'Sports' LIMIT 1), 'Olympics', '1'),
((SELECT catID FROM categories WHERE catname = 'Sports' LIMIT 1), 'Extreme Sports', '1'),
((SELECT catID FROM categories WHERE catname = 'Sports' LIMIT 1), 'Tennis', '1'),
((SELECT catID FROM categories WHERE catname = 'Gaming' LIMIT 1), 'PC Gaming', '1'),
((SELECT catID FROM categories WHERE catname = 'Gaming' LIMIT 1), 'Console Gaming', '1'),
((SELECT catID FROM categories WHERE catname = 'Gaming' LIMIT 1), 'Mobile Games', '1'),
((SELECT catID FROM categories WHERE catname = 'Gaming' LIMIT 1), 'Walkthrough', '1'),
((SELECT catID FROM categories WHERE catname = 'Gaming' LIMIT 1), 'Esports', '1'),
((SELECT catID FROM categories WHERE catname = 'Gaming' LIMIT 1), 'Retro Gaming', '1'),
((SELECT catID FROM categories WHERE catname = 'Education' LIMIT 1), 'Math', '1'),
((SELECT catID FROM categories WHERE catname = 'Education' LIMIT 1), 'Science', '1'),
((SELECT catID FROM categories WHERE catname = 'Education' LIMIT 1), 'History', '1'),
((SELECT catID FROM categories WHERE catname = 'Education' LIMIT 1), 'Language Learning', '1'),
((SELECT catID FROM categories WHERE catname = 'Education' LIMIT 1), 'Coding Tutorials', '1'),
((SELECT catID FROM categories WHERE catname = 'Education' LIMIT 1), 'Exam Prep', '1'),
((SELECT catID FROM categories WHERE catname = 'Howto & Style' LIMIT 1), 'Cooking', '1'),
((SELECT catID FROM categories WHERE catname = 'Howto & Style' LIMIT 1), 'DIY', '1'),
((SELECT catID FROM categories WHERE catname = 'Howto & Style' LIMIT 1), 'Fashion', '1'),
((SELECT catID FROM categories WHERE catname = 'Howto & Style' LIMIT 1), 'Beauty', '1'),
((SELECT catID FROM categories WHERE catname = 'Howto & Style' LIMIT 1), 'Home Improvement', '1'),
((SELECT catID FROM categories WHERE catname = 'Science & Technology' LIMIT 1), 'Programming', '1'),
((SELECT catID FROM categories WHERE catname = 'Science & Technology' LIMIT 1), 'Hardware', '1'),
((SELECT catID FROM categories WHERE catname = 'Science & Technology' LIMIT 1), 'Software Reviews', '1'),
((SELECT catID FROM categories WHERE catname = 'Science & Technology' LIMIT 1), 'Space', '1'),
((SELECT catID FROM categories WHERE catname = 'Science & Technology' LIMIT 1), 'AI & Machine Learning', '1'),
((SELECT catID FROM categories WHERE catname = 'Science & Technology' LIMIT 1), 'Cybersecurity', '1'),
((SELECT catID FROM categories WHERE catname = 'News & Politics' LIMIT 1), 'Breaking News', '1'),
((SELECT catID FROM categories WHERE catname = 'News & Politics' LIMIT 1), 'Politics', '1'),
((SELECT catID FROM categories WHERE catname = 'News & Politics' LIMIT 1), 'Documentary', '1'),
((SELECT catID FROM categories WHERE catname = 'News & Politics' LIMIT 1), 'Opinion', '1'),
((SELECT catID FROM categories WHERE catname = 'Entertainment' LIMIT 1), 'Movie Trailers', '1'),
((SELECT catID FROM categories WHERE catname = 'Entertainment' LIMIT 1), 'TV Shows', '1'),
((SELECT catID FROM categories WHERE catname = 'Entertainment' LIMIT 1), 'Celebrity', '1'),
((SELECT catID FROM categories WHERE catname = 'Entertainment' LIMIT 1), 'Reality', '1'),
((SELECT catID FROM categories WHERE catname = 'People & Blogs' LIMIT 1), 'Vlogs', '1'),
((SELECT catID FROM categories WHERE catname = 'People & Blogs' LIMIT 1), 'Day in the Life', '1'),
((SELECT catID FROM categories WHERE catname = 'People & Blogs' LIMIT 1), 'Challenges', '1'),
((SELECT catID FROM categories WHERE catname = 'People & Blogs' LIMIT 1), 'Reactions', '1'),
((SELECT catID FROM categories WHERE catname = 'Film & Animation' LIMIT 1), 'Short Films', '1'),
((SELECT catID FROM categories WHERE catname = 'Film & Animation' LIMIT 1), 'Animation', '1'),
((SELECT catID FROM categories WHERE catname = 'Film & Animation' LIMIT 1), 'Stop Motion', '1'),
((SELECT catID FROM categories WHERE catname = 'Film & Animation' LIMIT 1), 'Documentary', '1'),
((SELECT catID FROM categories WHERE catname = 'Travel & Events' LIMIT 1), 'Travel Vlogs', '1'),
((SELECT catID FROM categories WHERE catname = 'Travel & Events' LIMIT 1), 'Adventure', '1'),
((SELECT catID FROM categories WHERE catname = 'Travel & Events' LIMIT 1), 'Food Travel', '1'),
((SELECT catID FROM categories WHERE catname = 'Travel & Events' LIMIT 1), 'Events', '1'),
((SELECT catID FROM categories WHERE catname = 'Autos & Vehicles' LIMIT 1), 'Car Reviews', '1'),
((SELECT catID FROM categories WHERE catname = 'Autos & Vehicles' LIMIT 1), 'Motorcycles', '1'),
((SELECT catID FROM categories WHERE catname = 'Autos & Vehicles' LIMIT 1), 'Racing', '1'),
((SELECT catID FROM categories WHERE catname = 'Autos & Vehicles' LIMIT 1), 'How to Drive', '1'),
((SELECT catID FROM categories WHERE catname = 'Pets & Animals' LIMIT 1), 'Dogs', '1'),
((SELECT catID FROM categories WHERE catname = 'Pets & Animals' LIMIT 1), 'Cats', '1'),
((SELECT catID FROM categories WHERE catname = 'Pets & Animals' LIMIT 1), 'Wildlife', '1'),
((SELECT catID FROM categories WHERE catname = 'Pets & Animals' LIMIT 1), 'Aquarium', '1'),
((SELECT catID FROM categories WHERE catname = 'Nonprofits & Activism' LIMIT 1), 'Environment', '1'),
((SELECT catID FROM categories WHERE catname = 'Nonprofits & Activism' LIMIT 1), 'Human Rights', '1'),
((SELECT catID FROM categories WHERE catname = 'Nonprofits & Activism' LIMIT 1), 'Charity', '1'),
((SELECT catID FROM categories WHERE catname = 'Nonprofits & Activism' LIMIT 1), 'Awareness', '1');

-- =============================================================================
-- TAGS (for tag cloud and "All tags" page; parentID 0 = main tag)
-- =============================================================================
INSERT INTO `tagging` (`tagname`, `parentID`, `status`) VALUES
('tutorial', 0, '1'),
('music', 0, '1'),
('comedy', 0, '1'),
('gaming', 0, '1'),
('sports', 0, '1'),
('news', 0, '1'),
('howto', 0, '1'),
('review', 0, '1'),
('vlog', 0, '1'),
('education', 0, '1'),
('tech', 0, '1'),
('cooking', 0, '1'),
('travel', 0, '1'),
('fitness', 0, '1'),
('movie', 0, '1'),
('live', 0, '1'),
('music video', 0, '1'),
('documentary', 0, '1'),
('funny', 0, '1'),
('science', 0, '1');

-- Show subcategories in the sidebar when a category is selected (optional)
UPDATE `extra` SET `Showsubcategories` = 'Yes' WHERE `ID` = 1;

-- End of seed data.
