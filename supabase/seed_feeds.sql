-- Seed popular feeds into the catalog
-- This script populates feed_catalog with ~500 popular feeds across all categories

-- First, get category IDs
DO $$
DECLARE
    news_id UUID;
    tech_id UUID;
    science_id UUID;
    culture_id UUID;
    business_id UUID;
    sports_id UUID;
    entertainment_id UUID;
    indie_id UUID;
BEGIN
    SELECT id INTO news_id FROM feed_categories WHERE slug = 'news';
    SELECT id INTO tech_id FROM feed_categories WHERE slug = 'tech';
    SELECT id INTO science_id FROM feed_categories WHERE slug = 'science';
    SELECT id INTO culture_id FROM feed_categories WHERE slug = 'culture';
    SELECT id INTO business_id FROM feed_categories WHERE slug = 'business';
    SELECT id INTO sports_id FROM feed_categories WHERE slug = 'sports';
    SELECT id INTO entertainment_id FROM feed_categories WHERE slug = 'entertainment';
    SELECT id INTO indie_id FROM feed_categories WHERE slug = 'indie-blogs';

    -- ============================================
    -- NEWS FEEDS (~65)
    -- ============================================
    INSERT INTO feed_catalog (url, title, description, site_url, subscriber_count, is_indie_human) VALUES
    ('https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml', 'The New York Times', 'Breaking news and in-depth analysis', 'https://nytimes.com', 892, false),
    ('https://feeds.washingtonpost.com/rss/world', 'Washington Post - World', 'World news coverage', 'https://washingtonpost.com', 654, false),
    ('https://feeds.bbci.co.uk/news/rss.xml', 'BBC News', 'Breaking news from the BBC', 'https://bbc.com/news', 1243, false),
    ('https://www.theguardian.com/world/rss', 'The Guardian - World', 'World news and comment from the Guardian', 'https://theguardian.com', 876, false),
    ('https://feeds.reuters.com/reuters/topNews', 'Reuters Top News', 'Top stories from Reuters', 'https://reuters.com', 1087, false),
    ('https://feeds.npr.org/1001/rss.xml', 'NPR News', 'National Public Radio news', 'https://npr.org', 743, false),
    ('http://rss.cnn.com/rss/edition.rss', 'CNN', 'Breaking news from CNN', 'https://cnn.com', 932, false),
    ('https://feeds.apnews.com/rss/apf-topnews', 'Associated Press', 'Top news from AP', 'https://apnews.com', 821, false),
    ('https://www.aljazeera.com/xml/rss/all.xml', 'Al Jazeera', 'News from Al Jazeera English', 'https://aljazeera.com', 534, false),
    ('https://rss.politico.com/politics-news.xml', 'Politico', 'Political news and analysis', 'https://politico.com', 445, false),
    ('https://thehill.com/feed/', 'The Hill', 'Political news from Capitol Hill', 'https://thehill.com', 398, false),
    ('https://feeds.axios.com/axios-politics', 'Axios Politics', 'Smart brevity political news', 'https://axios.com', 367, false),
    ('https://www.economist.com/rss', 'The Economist', 'Analysis of world affairs', 'https://economist.com', 654, false),
    ('https://feeds.propublica.org/propublica/main', 'ProPublica', 'Investigative journalism', 'https://propublica.org', 312, false),
    ('https://theintercept.com/feed/?rss', 'The Intercept', 'Adversarial journalism', 'https://theintercept.com', 287, false),
    ('https://www.vox.com/rss/index.xml', 'Vox', 'Explanatory journalism', 'https://vox.com', 523, false),
    ('https://www.theatlantic.com/feed/all/', 'The Atlantic', 'News and analysis', 'https://theatlantic.com', 612, false),
    ('https://slate.com/feeds/all.rss', 'Slate', 'News and culture', 'https://slate.com', 398, false),
    ('https://www.newyorker.com/feed/everything', 'The New Yorker', 'Reporting, commentary, criticism', 'https://newyorker.com', 543, false),
    ('https://fivethirtyeight.com/features/feed/', 'FiveThirtyEight', 'Data-driven news', 'https://fivethirtyeight.com', 412, false),
    ('https://www.pbs.org/newshour/feeds/rss/headlines', 'PBS NewsHour', 'In-depth news', 'https://pbs.org/newshour', 387, false),
    ('https://feeds.feedburner.com/time/topstories', 'TIME', 'Top stories from TIME', 'https://time.com', 534, false),
    ('https://www.usatoday.com/rss/', 'USA Today', 'National news', 'https://usatoday.com', 445, false),
    ('https://www.latimes.com/rss2.0.xml', 'Los Angeles Times', 'California and national news', 'https://latimes.com', 398, false),
    ('https://feeds.chicagotribune.com/chicagotribune/news/', 'Chicago Tribune', 'Chicago news', 'https://chicagotribune.com', 312, false),
    ('https://feeds.sfgate.com/sfgate/rss/feeds/news', 'San Francisco Chronicle', 'Bay Area news', 'https://sfchronicle.com', 287, false),
    ('https://feeds.a]azeera.com/asia-pacific/rss', 'Al Jazeera Asia', 'Asia Pacific news', 'https://aljazeera.com', 234, false),
    ('https://japantoday.com/feed', 'Japan Today', 'Japan news in English', 'https://japantoday.com', 198, false),
    ('https://www.scmp.com/rss/91/feed', 'South China Morning Post', 'Hong Kong and China news', 'https://scmp.com', 345, false),
    ('https://www.france24.com/en/rss', 'France 24', 'International news from France', 'https://france24.com', 287, false),
    ('https://www.dw.com/rss/en/all/rss-en-all', 'Deutsche Welle', 'German international broadcaster', 'https://dw.com', 312, false),
    ('https://www.abc.net.au/news/feed/51120/rss.xml', 'ABC News Australia', 'Australian news', 'https://abc.net.au/news', 298, false),
    ('https://www.cbc.ca/cmlink/rss-topstories', 'CBC News', 'Canadian news', 'https://cbc.ca', 365, false),
    ('https://feeds.bbci.co.uk/news/world/rss.xml', 'BBC World News', 'World news from BBC', 'https://bbc.com/news/world', 876, false),
    ('https://www.independent.co.uk/rss', 'The Independent', 'UK news', 'https://independent.co.uk', 423, false),
    ('https://feeds.skynews.com/feeds/rss/home.xml', 'Sky News', 'Breaking news from Sky', 'https://news.sky.com', 398, false),
    ('https://www.dailymail.co.uk/articles.rss', 'Daily Mail', 'UK news and entertainment', 'https://dailymail.co.uk', 567, false),
    ('https://www.telegraph.co.uk/rss.xml', 'The Telegraph', 'UK news and analysis', 'https://telegraph.co.uk', 412, false),
    ('https://rss.nytimes.com/services/xml/rss/nyt/World.xml', 'NYT World', 'World news from NYT', 'https://nytimes.com/section/world', 654, false),
    ('https://rss.nytimes.com/services/xml/rss/nyt/Politics.xml', 'NYT Politics', 'Political coverage', 'https://nytimes.com/section/politics', 598, false),
    ('https://rss.nytimes.com/services/xml/rss/nyt/US.xml', 'NYT U.S.', 'U.S. news', 'https://nytimes.com/section/us', 534, false),
    ('https://www.theguardian.com/us-news/rss', 'Guardian US', 'US news from the Guardian', 'https://theguardian.com/us-news', 487, false),
    ('https://www.theguardian.com/uk-news/rss', 'Guardian UK', 'UK news', 'https://theguardian.com/uk-news', 456, false),
    ('https://feeds.washingtonpost.com/rss/politics', 'Washington Post Politics', 'Political news', 'https://washingtonpost.com/politics', 512, false),
    ('https://feeds.washingtonpost.com/rss/national', 'Washington Post National', 'National news', 'https://washingtonpost.com/national', 478, false),
    ('https://rss.politico.com/playbook.xml', 'Politico Playbook', 'Daily political briefing', 'https://politico.com/playbook', 387, false),
    ('https://theweek.com/rss.xml', 'The Week', 'News roundup', 'https://theweek.com', 298, false),
    ('https://www.newstatesman.com/feed', 'New Statesman', 'British politics and culture', 'https://newstatesman.com', 267, false),
    ('https://www.spectator.co.uk/rss', 'The Spectator', 'UK politics magazine', 'https://spectator.co.uk', 289, false),
    ('https://www.motherjones.com/feed/', 'Mother Jones', 'Progressive journalism', 'https://motherjones.com', 312, false),
    ('https://reason.com/feed/', 'Reason', 'Libertarian news and opinion', 'https://reason.com', 287, false),
    ('https://www.nationalreview.com/feed/', 'National Review', 'Conservative news', 'https://nationalreview.com', 345, false),
    ('https://www.thenation.com/feed/', 'The Nation', 'Progressive journalism', 'https://thenation.com', 298, false),
    ('https://jacobin.com/feed/', 'Jacobin', 'Socialist perspective', 'https://jacobin.com', 234, false),
    ('https://currentaffairs.org/feed', 'Current Affairs', 'Politics and culture', 'https://currentaffairs.org', 198, false),
    ('https://www.rawstory.com/feed/', 'Raw Story', 'Progressive news', 'https://rawstory.com', 267, false),
    ('https://www.commondreams.org/rss.xml', 'Common Dreams', 'Progressive news', 'https://commondreams.org', 234, false),
    ('https://truthout.org/feed/', 'Truthout', 'Independent journalism', 'https://truthout.org', 198, false),
    ('https://www.democracynow.org/democracynow.rss', 'Democracy Now!', 'Independent news', 'https://democracynow.org', 287, false),
    ('https://www.rt.com/rss/', 'RT News', 'Russian international news', 'https://rt.com', 234, false),
    ('https://feeds.feedburner.com/breitbart', 'Breitbart', 'Conservative news', 'https://breitbart.com', 398, false),
    ('https://www.dailywire.com/feeds/rss.xml', 'Daily Wire', 'Conservative news', 'https://dailywire.com', 345, false),
    ('https://www.foxnews.com/about/rss/', 'Fox News', 'Conservative news network', 'https://foxnews.com', 678, false),
    ('https://nypost.com/feed/', 'New York Post', 'New York news', 'https://nypost.com', 456, false)
    ON CONFLICT (url) DO UPDATE SET subscriber_count = EXCLUDED.subscriber_count;

    -- Link news feeds to category
    INSERT INTO feed_catalog_categories (feed_catalog_id, category_id)
    SELECT fc.id, news_id FROM feed_catalog fc
    WHERE fc.url LIKE '%nytimes%' OR fc.url LIKE '%washingtonpost%' OR fc.url LIKE '%bbc%'
       OR fc.url LIKE '%guardian%' OR fc.url LIKE '%reuters%' OR fc.url LIKE '%npr%'
       OR fc.url LIKE '%cnn%' OR fc.url LIKE '%apnews%' OR fc.url LIKE '%aljazeera%'
       OR fc.url LIKE '%politico%' OR fc.url LIKE '%thehill%' OR fc.url LIKE '%axios%'
       OR fc.url LIKE '%economist%' OR fc.url LIKE '%propublica%' OR fc.url LIKE '%intercept%'
       OR fc.url LIKE '%vox%' OR fc.url LIKE '%theatlantic%' OR fc.url LIKE '%slate%'
       OR fc.url LIKE '%newyorker%' OR fc.url LIKE '%fivethirtyeight%' OR fc.url LIKE '%pbs%'
       OR fc.url LIKE '%time.com%' OR fc.url LIKE '%usatoday%' OR fc.url LIKE '%latimes%'
       OR fc.url LIKE '%tribune%' OR fc.url LIKE '%sfgate%' OR fc.url LIKE '%japantoday%'
       OR fc.url LIKE '%scmp%' OR fc.url LIKE '%france24%' OR fc.url LIKE '%dw.com%'
       OR fc.url LIKE '%abc.net.au%' OR fc.url LIKE '%cbc.ca%' OR fc.url LIKE '%independent%'
       OR fc.url LIKE '%skynews%' OR fc.url LIKE '%dailymail%' OR fc.url LIKE '%telegraph%'
       OR fc.url LIKE '%theweek%' OR fc.url LIKE '%newstatesman%' OR fc.url LIKE '%spectator%'
       OR fc.url LIKE '%motherjones%' OR fc.url LIKE '%reason.com%' OR fc.url LIKE '%nationalreview%'
       OR fc.url LIKE '%thenation%' OR fc.url LIKE '%jacobin%' OR fc.url LIKE '%currentaffairs%'
       OR fc.url LIKE '%rawstory%' OR fc.url LIKE '%commondreams%' OR fc.url LIKE '%truthout%'
       OR fc.url LIKE '%democracynow%' OR fc.url LIKE '%rt.com%' OR fc.url LIKE '%breitbart%'
       OR fc.url LIKE '%dailywire%' OR fc.url LIKE '%foxnews%' OR fc.url LIKE '%nypost%'
    ON CONFLICT DO NOTHING;

    -- ============================================
    -- TECH FEEDS (~70)
    -- ============================================
    INSERT INTO feed_catalog (url, title, description, site_url, subscriber_count, is_indie_human) VALUES
    ('https://news.ycombinator.com/rss', 'Hacker News', 'Social news for hackers', 'https://news.ycombinator.com', 2341, false),
    ('https://feeds.feedburner.com/TechCrunch/', 'TechCrunch', 'Startup and technology news', 'https://techcrunch.com', 1876, false),
    ('https://www.theverge.com/rss/index.xml', 'The Verge', 'Technology, science, art, and culture', 'https://theverge.com', 1654, false),
    ('https://feeds.arstechnica.com/arstechnica/index', 'Ars Technica', 'Technology news and analysis', 'https://arstechnica.com', 1432, false),
    ('https://www.wired.com/feed/rss', 'WIRED', 'Technology and culture', 'https://wired.com', 1567, false),
    ('https://feeds.feedburner.com/Mashable', 'Mashable', 'Tech, culture, and entertainment', 'https://mashable.com', 987, false),
    ('https://www.engadget.com/rss.xml', 'Engadget', 'Technology news and reviews', 'https://engadget.com', 1123, false),
    ('https://www.cnet.com/rss/all/', 'CNET', 'Tech product reviews and news', 'https://cnet.com', 1234, false),
    ('https://www.zdnet.com/rss.xml', 'ZDNet', 'Business technology news', 'https://zdnet.com', 876, false),
    ('https://www.technologyreview.com/feed/', 'MIT Technology Review', 'Emerging technology analysis', 'https://technologyreview.com', 1098, false),
    ('https://feeds.feedburner.com/venturebeat/SZYF', 'VentureBeat', 'Tech news for decision makers', 'https://venturebeat.com', 765, false),
    ('https://www.recode.net/rss/index.xml', 'Recode', 'Tech business news', 'https://recode.net', 654, false),
    ('https://www.protocol.com/feeds/feed.rss', 'Protocol', 'Tech industry news', 'https://protocol.com', 543, false),
    ('https://stratechery.com/feed/', 'Stratechery', 'Tech strategy analysis', 'https://stratechery.com', 1234, true),
    ('https://daringfireball.net/feeds/main', 'Daring Fireball', 'Apple and technology commentary', 'https://daringfireball.net', 1567, true),
    ('https://kottke.org/feed/json', 'Kottke.org', 'Liberal arts 2.0', 'https://kottke.org', 987, true),
    ('https://www.macrumors.com/macrumors.xml', 'MacRumors', 'Apple news and rumors', 'https://macrumors.com', 1123, false),
    ('https://9to5mac.com/feed/', '9to5Mac', 'Apple news', 'https://9to5mac.com', 987, false),
    ('https://9to5google.com/feed/', '9to5Google', 'Google and Android news', 'https://9to5google.com', 876, false),
    ('https://www.androidcentral.com/rss.xml', 'Android Central', 'Android news and reviews', 'https://androidcentral.com', 765, false),
    ('https://www.androidpolice.com/feed/', 'Android Police', 'Android news', 'https://androidpolice.com', 698, false),
    ('https://www.xda-developers.com/feed/', 'XDA Developers', 'Mobile development community', 'https://xda-developers.com', 876, false),
    ('https://css-tricks.com/feed/', 'CSS-Tricks', 'Web design and development', 'https://css-tricks.com', 1234, false),
    ('https://www.smashingmagazine.com/feed/', 'Smashing Magazine', 'Web design and development', 'https://smashingmagazine.com', 1098, false),
    ('https://alistapart.com/main/feed/', 'A List Apart', 'Web design standards', 'https://alistapart.com', 765, false),
    ('https://blog.codinghorror.com/rss/', 'Coding Horror', 'Programming and human factors', 'https://codinghorror.com', 1432, true),
    ('https://www.joelonsoftware.com/feed/', 'Joel on Software', 'Software development insights', 'https://joelonsoftware.com', 1123, true),
    ('https://martinfowler.com/feed.atom', 'Martin Fowler', 'Software architecture', 'https://martinfowler.com', 987, true),
    ('https://blog.cleancoder.com/atom.xml', 'Clean Coder', 'Robert C. Martin on software', 'https://blog.cleancoder.com', 876, true),
    ('https://www.hanselman.com/blog/feed/rss', 'Scott Hanselman', 'Programming life', 'https://hanselman.com', 765, true),
    ('https://feeds.feedburner.com/2ality', '2ality', 'JavaScript and more', 'https://2ality.com', 654, true),
    ('https://overreacted.io/rss.xml', 'Overreacted', 'Dan Abramov on React', 'https://overreacted.io', 1234, true),
    ('https://kentcdodds.com/blog/rss.xml', 'Kent C. Dodds', 'JavaScript and testing', 'https://kentcdodds.com', 987, true),
    ('https://jvns.ca/atom.xml', 'Julia Evans', 'Programming zines and learning', 'https://jvns.ca', 1456, true),
    ('https://rachelbythebay.com/w/atom.xml', 'rachelbythebay', 'Systems programming stories', 'https://rachelbythebay.com', 876, true),
    ('https://danluu.com/atom.xml', 'Dan Luu', 'Programming and hardware', 'https://danluu.com', 987, true),
    ('https://blog.pragmaticengineer.com/rss/', 'Pragmatic Engineer', 'Software engineering insights', 'https://blog.pragmaticengineer.com', 1543, true),
    ('https://www.schneier.com/feed/', 'Schneier on Security', 'Security and privacy', 'https://schneier.com', 1234, true),
    ('https://krebsonsecurity.com/feed/', 'Krebs on Security', 'Security news', 'https://krebsonsecurity.com', 1098, true),
    ('https://www.troyhunt.com/rss/', 'Troy Hunt', 'Web security', 'https://troyhunt.com', 876, true),
    ('https://blog.cloudflare.com/rss/', 'Cloudflare Blog', 'Internet infrastructure', 'https://blog.cloudflare.com', 1234, false),
    ('https://netflixtechblog.com/feed', 'Netflix Tech Blog', 'Engineering at Netflix', 'https://netflixtechblog.com', 1543, false),
    ('https://engineering.fb.com/feed/', 'Meta Engineering', 'Engineering at Meta', 'https://engineering.fb.com', 1234, false),
    ('https://blog.google/rss/', 'Google Blog', 'News from Google', 'https://blog.google', 1654, false),
    ('https://aws.amazon.com/blogs/aws/feed/', 'AWS Blog', 'Amazon Web Services news', 'https://aws.amazon.com/blogs/aws', 1432, false),
    ('https://azure.microsoft.com/en-us/blog/feed/', 'Azure Blog', 'Microsoft Azure updates', 'https://azure.microsoft.com/blog', 1098, false),
    ('https://github.blog/feed/', 'GitHub Blog', 'News from GitHub', 'https://github.blog', 1765, false),
    ('https://www.docker.com/blog/feed/', 'Docker Blog', 'Container news', 'https://docker.com/blog', 876, false),
    ('https://kubernetes.io/feed.xml', 'Kubernetes Blog', 'Container orchestration', 'https://kubernetes.io/blog', 987, false),
    ('https://blog.rust-lang.org/feed.xml', 'Rust Blog', 'Rust programming language', 'https://blog.rust-lang.org', 1098, false),
    ('https://blog.golang.org/feed.atom', 'Go Blog', 'Go programming language', 'https://blog.golang.org', 987, false),
    ('https://devblogs.microsoft.com/typescript/feed/', 'TypeScript Blog', 'TypeScript updates', 'https://devblogs.microsoft.com/typescript', 876, false),
    ('https://blog.python.org/feeds/posts/default', 'Python Blog', 'Python language news', 'https://blog.python.org', 1234, false),
    ('https://rubyonrails.org/feed.xml', 'Ruby on Rails Blog', 'Rails updates', 'https://rubyonrails.org/blog', 654, false),
    ('https://laravel-news.com/feed', 'Laravel News', 'Laravel PHP framework', 'https://laravel-news.com', 765, false),
    ('https://reactjs.org/feed.xml', 'React Blog', 'React updates', 'https://reactjs.org/blog', 1432, false),
    ('https://svelte.dev/blog/rss.xml', 'Svelte Blog', 'Svelte framework', 'https://svelte.dev/blog', 876, false),
    ('https://blog.vuejs.org/feed.rss', 'Vue.js Blog', 'Vue framework updates', 'https://blog.vuejs.org', 987, false),
    ('https://angular.io/feed.xml', 'Angular Blog', 'Angular framework', 'https://blog.angular.io', 876, false),
    ('https://nodejs.org/en/feed/blog.xml', 'Node.js Blog', 'Node.js updates', 'https://nodejs.org/blog', 1098, false),
    ('https://deno.com/blog/rss.xml', 'Deno Blog', 'Deno runtime', 'https://deno.com/blog', 654, false),
    ('https://vercel.com/blog/rss.xml', 'Vercel Blog', 'Frontend cloud platform', 'https://vercel.com/blog', 987, false),
    ('https://www.netlify.com/blog/feed.xml', 'Netlify Blog', 'Web development platform', 'https://netlify.com/blog', 765, false),
    ('https://supabase.com/blog/rss.xml', 'Supabase Blog', 'Open source Firebase alternative', 'https://supabase.com/blog', 876, false),
    ('https://planetscale.com/blog/rss.xml', 'PlanetScale Blog', 'Serverless MySQL', 'https://planetscale.com/blog', 654, false),
    ('https://www.infoq.com/feed/', 'InfoQ', 'Software development news', 'https://infoq.com', 987, false),
    ('https://thenewstack.io/feed/', 'The New Stack', 'Cloud native development', 'https://thenewstack.io', 765, false),
    ('https://www.phoronix.com/rss.php', 'Phoronix', 'Linux and open source', 'https://phoronix.com', 876, false),
    ('https://lwn.net/headlines/rss', 'LWN.net', 'Linux and free software', 'https://lwn.net', 765, false),
    ('https://www.omgubuntu.co.uk/feed', 'OMG! Ubuntu!', 'Ubuntu Linux news', 'https://omgubuntu.co.uk', 654, false)
    ON CONFLICT (url) DO UPDATE SET subscriber_count = EXCLUDED.subscriber_count;

    -- Link tech feeds to category
    INSERT INTO feed_catalog_categories (feed_catalog_id, category_id)
    SELECT fc.id, tech_id FROM feed_catalog fc
    WHERE fc.url LIKE '%ycombinator%' OR fc.url LIKE '%techcrunch%' OR fc.url LIKE '%theverge%'
       OR fc.url LIKE '%arstechnica%' OR fc.url LIKE '%wired%' OR fc.url LIKE '%mashable%'
       OR fc.url LIKE '%engadget%' OR fc.url LIKE '%cnet%' OR fc.url LIKE '%zdnet%'
       OR fc.url LIKE '%technologyreview%' OR fc.url LIKE '%venturebeat%' OR fc.url LIKE '%recode%'
       OR fc.url LIKE '%protocol%' OR fc.url LIKE '%stratechery%' OR fc.url LIKE '%daringfireball%'
       OR fc.url LIKE '%kottke%' OR fc.url LIKE '%macrumors%' OR fc.url LIKE '%9to5%'
       OR fc.url LIKE '%android%' OR fc.url LIKE '%xda%' OR fc.url LIKE '%css-tricks%'
       OR fc.url LIKE '%smashingmagazine%' OR fc.url LIKE '%alistapart%' OR fc.url LIKE '%codinghorror%'
       OR fc.url LIKE '%joelonsoftware%' OR fc.url LIKE '%martinfowler%' OR fc.url LIKE '%cleancoder%'
       OR fc.url LIKE '%hanselman%' OR fc.url LIKE '%2ality%' OR fc.url LIKE '%overreacted%'
       OR fc.url LIKE '%kentcdodds%' OR fc.url LIKE '%jvns%' OR fc.url LIKE '%rachelbythebay%'
       OR fc.url LIKE '%danluu%' OR fc.url LIKE '%pragmaticengineer%' OR fc.url LIKE '%schneier%'
       OR fc.url LIKE '%krebsonsecurity%' OR fc.url LIKE '%troyhunt%' OR fc.url LIKE '%cloudflare%'
       OR fc.url LIKE '%netflix%' OR fc.url LIKE '%engineering.fb%' OR fc.url LIKE '%blog.google%'
       OR fc.url LIKE '%aws.amazon%' OR fc.url LIKE '%azure%' OR fc.url LIKE '%github%'
       OR fc.url LIKE '%docker%' OR fc.url LIKE '%kubernetes%' OR fc.url LIKE '%rust-lang%'
       OR fc.url LIKE '%golang%' OR fc.url LIKE '%typescript%' OR fc.url LIKE '%python%'
       OR fc.url LIKE '%rubyonrails%' OR fc.url LIKE '%laravel%' OR fc.url LIKE '%reactjs%'
       OR fc.url LIKE '%svelte%' OR fc.url LIKE '%vuejs%' OR fc.url LIKE '%angular%'
       OR fc.url LIKE '%nodejs%' OR fc.url LIKE '%deno%' OR fc.url LIKE '%vercel%'
       OR fc.url LIKE '%netlify%' OR fc.url LIKE '%supabase%' OR fc.url LIKE '%planetscale%'
       OR fc.url LIKE '%infoq%' OR fc.url LIKE '%thenewstack%' OR fc.url LIKE '%phoronix%'
       OR fc.url LIKE '%lwn.net%' OR fc.url LIKE '%omgubuntu%'
    ON CONFLICT DO NOTHING;

    -- ============================================
    -- SCIENCE FEEDS (~60)
    -- ============================================
    INSERT INTO feed_catalog (url, title, description, site_url, subscriber_count, is_indie_human) VALUES
    ('https://www.nature.com/nature.rss', 'Nature', 'International weekly journal of science', 'https://nature.com', 1876, false),
    ('https://www.science.org/rss/news_current.xml', 'Science Magazine', 'AAAS science news', 'https://science.org', 1654, false),
    ('https://www.scientificamerican.com/feed/', 'Scientific American', 'Science news and analysis', 'https://scientificamerican.com', 1432, false),
    ('https://www.newscientist.com/feed/home/', 'New Scientist', 'Science and technology news', 'https://newscientist.com', 1234, false),
    ('https://www.quantamagazine.org/feed/', 'Quanta Magazine', 'Science and math coverage', 'https://quantamagazine.org', 1567, false),
    ('https://phys.org/rss-feed/', 'Phys.org', 'Physics and science news', 'https://phys.org', 987, false),
    ('https://www.sciencedaily.com/rss/all.xml', 'ScienceDaily', 'Science news', 'https://sciencedaily.com', 1098, false),
    ('https://www.livescience.com/feeds/all', 'Live Science', 'Science news and features', 'https://livescience.com', 876, false),
    ('https://www.space.com/feeds/all', 'Space.com', 'Space and astronomy', 'https://space.com', 1234, false),
    ('https://www.nasa.gov/rss/dyn/breaking_news.rss', 'NASA Breaking News', 'NASA updates', 'https://nasa.gov', 1654, false),
    ('https://www.nasa.gov/rss/dyn/lg_image_of_the_day.rss', 'NASA Image of the Day', 'Daily space imagery', 'https://nasa.gov', 987, false),
    ('https://apod.nasa.gov/apod.rss', 'Astronomy Picture of the Day', 'Daily astronomy images', 'https://apod.nasa.gov', 1432, false),
    ('https://www.esa.int/rssfeed/Our_Activities/Space_Science', 'ESA Space Science', 'European Space Agency', 'https://esa.int', 765, false),
    ('https://spacenews.com/feed/', 'SpaceNews', 'Space industry news', 'https://spacenews.com', 654, false),
    ('https://www.universetoday.com/feed/', 'Universe Today', 'Space and astronomy news', 'https://universetoday.com', 876, false),
    ('https://skyandtelescope.org/feed/', 'Sky & Telescope', 'Astronomy news', 'https://skyandtelescope.org', 654, false),
    ('https://www.planetary.org/feed', 'The Planetary Society', 'Space exploration advocacy', 'https://planetary.org', 543, false),
    ('https://arstechnica.com/science/feed/', 'Ars Technica Science', 'Science coverage', 'https://arstechnica.com/science', 987, false),
    ('https://www.theatlantic.com/feed/channel/science/', 'The Atlantic - Science', 'Science reporting', 'https://theatlantic.com/science', 765, false),
    ('https://www.smithsonianmag.com/rss/science-nature/', 'Smithsonian Science', 'Science from Smithsonian', 'https://smithsonianmag.com', 654, false),
    ('https://www.nationalgeographic.com/science/feed/', 'National Geographic Science', 'Science and exploration', 'https://nationalgeographic.com', 1098, false),
    ('https://www.discovermagazine.com/rss/all', 'Discover Magazine', 'Science for curious minds', 'https://discovermagazine.com', 765, false),
    ('https://www.popsci.com/feed/', 'Popular Science', 'Science and technology', 'https://popsci.com', 876, false),
    ('https://www.popularmechanics.com/rss/', 'Popular Mechanics', 'Science and DIY', 'https://popularmechanics.com', 765, false),
    ('https://www.inverse.com/rss', 'Inverse', 'Science and innovation', 'https://inverse.com', 654, false),
    ('https://www.futurity.org/feed/', 'Futurity', 'Research news from universities', 'https://futurity.org', 543, false),
    ('https://theconversation.com/us/science-technology/articles.atom', 'The Conversation - Science', 'Academic science writing', 'https://theconversation.com', 876, false),
    ('https://www.sciencenews.org/feed', 'Science News', 'Science news since 1921', 'https://sciencenews.org', 765, false),
    ('https://www.the-scientist.com/rss', 'The Scientist', 'Life sciences news', 'https://the-scientist.com', 654, false),
    ('https://blogs.scientificamerican.com/feed/', 'Scientific American Blogs', 'Science blogs', 'https://scientificamerican.com/blogs', 543, false),
    ('https://www.cell.com/cell/current.rss', 'Cell Journal', 'Biology research', 'https://cell.com', 987, false),
    ('https://www.pnas.org/rss/current.xml', 'PNAS', 'Proceedings of the National Academy of Sciences', 'https://pnas.org', 876, false),
    ('https://journals.plos.org/plosone/feed/atom', 'PLOS ONE', 'Open access research', 'https://plos.org', 765, false),
    ('https://www.chemistryworld.com/rss', 'Chemistry World', 'Chemistry news', 'https://chemistryworld.com', 543, false),
    ('https://physicsworld.com/feed/', 'Physics World', 'Physics news', 'https://physicsworld.com', 654, false),
    ('https://www.psychologytoday.com/us/blog/feed', 'Psychology Today', 'Psychology and mental health', 'https://psychologytoday.com', 876, false),
    ('https://www.livescience.com/feeds/all', 'Live Science', 'Science news', 'https://livescience.com', 765, false),
    ('https://www.eurekalert.org/rss/technology.xml', 'EurekAlert! Technology', 'Research news', 'https://eurekalert.org', 543, false),
    ('https://www.iflscience.com/feed', 'IFLScience', 'Science entertainment', 'https://iflscience.com', 654, false),
    ('https://aeon.co/feed.rss', 'Aeon', 'Ideas and culture', 'https://aeon.co', 765, true),
    ('https://nautil.us/feed/', 'Nautilus', 'Science connected', 'https://nautil.us', 876, false),
    ('https://www.realclearscience.com/index.xml', 'RealClearScience', 'Science news aggregator', 'https://realclearscience.com', 543, false),
    ('https://www.sciencealert.com/feed', 'ScienceAlert', 'Science news', 'https://sciencealert.com', 876, false),
    ('https://www.earth.com/feed/', 'Earth.com', 'Environment and nature', 'https://earth.com', 543, false),
    ('https://www.carbonbrief.org/feed', 'Carbon Brief', 'Climate science and policy', 'https://carbonbrief.org', 654, false),
    ('https://insideclimatenews.org/feed/', 'Inside Climate News', 'Climate journalism', 'https://insideclimatenews.org', 543, false),
    ('https://grist.org/feed/', 'Grist', 'Environmental news', 'https://grist.org', 654, false),
    ('https://www.treehugger.com/feeds/all', 'Treehugger', 'Sustainability news', 'https://treehugger.com', 543, false),
    ('https://e360.yale.edu/feed', 'Yale Environment 360', 'Environmental journalism', 'https://e360.yale.edu', 654, false),
    ('https://www.anthropocenemagazine.org/feed/', 'Anthropocene Magazine', 'Sustainability science', 'https://anthropocenemagazine.org', 432, false),
    ('https://hakaimagazine.com/feed/', 'Hakai Magazine', 'Coastal science and society', 'https://hakaimagazine.com', 543, false),
    ('https://undark.org/feed/', 'Undark', 'Science journalism', 'https://undark.org', 432, false),
    ('https://www.symmetrymagazine.org/feed', 'Symmetry Magazine', 'Particle physics', 'https://symmetrymagazine.org', 543, false),
    ('https://cerncourier.com/feed/', 'CERN Courier', 'Particle physics news', 'https://cerncourier.com', 432, false),
    ('https://www.sciencefriday.com/feed/', 'Science Friday', 'Science radio show', 'https://sciencefriday.com', 765, false),
    ('https://www.radiolab.org/feeds/feed.xml', 'Radiolab', 'Science and philosophy', 'https://radiolab.org', 876, false),
    ('https://www.wnycstudios.org/feeds/shows/radiolab', 'Radiolab Podcast', 'Science podcast', 'https://radiolab.org', 765, false),
    ('https://waitbutwhy.com/feed', 'Wait But Why', 'Long-form explainers', 'https://waitbutwhy.com', 1234, true)
    ON CONFLICT (url) DO UPDATE SET subscriber_count = EXCLUDED.subscriber_count;

    -- Link science feeds to category
    INSERT INTO feed_catalog_categories (feed_catalog_id, category_id)
    SELECT fc.id, science_id FROM feed_catalog fc
    WHERE fc.url LIKE '%nature.com%' OR fc.url LIKE '%science.org%' OR fc.url LIKE '%scientificamerican%'
       OR fc.url LIKE '%newscientist%' OR fc.url LIKE '%quantamagazine%' OR fc.url LIKE '%phys.org%'
       OR fc.url LIKE '%sciencedaily%' OR fc.url LIKE '%livescience%' OR fc.url LIKE '%space.com%'
       OR fc.url LIKE '%nasa.gov%' OR fc.url LIKE '%apod.nasa%' OR fc.url LIKE '%esa.int%'
       OR fc.url LIKE '%spacenews%' OR fc.url LIKE '%universetoday%' OR fc.url LIKE '%skyandtelescope%'
       OR fc.url LIKE '%planetary.org%' OR fc.url LIKE '%smithsonianmag%' OR fc.url LIKE '%nationalgeographic%'
       OR fc.url LIKE '%discovermagazine%' OR fc.url LIKE '%popsci%' OR fc.url LIKE '%popularmechanics%'
       OR fc.url LIKE '%inverse%' OR fc.url LIKE '%futurity%' OR fc.url LIKE '%theconversation%'
       OR fc.url LIKE '%sciencenews%' OR fc.url LIKE '%the-scientist%' OR fc.url LIKE '%cell.com%'
       OR fc.url LIKE '%pnas.org%' OR fc.url LIKE '%plos%' OR fc.url LIKE '%chemistryworld%'
       OR fc.url LIKE '%physicsworld%' OR fc.url LIKE '%psychologytoday%' OR fc.url LIKE '%eurekalert%'
       OR fc.url LIKE '%iflscience%' OR fc.url LIKE '%aeon.co%' OR fc.url LIKE '%nautil%'
       OR fc.url LIKE '%realclearscience%' OR fc.url LIKE '%sciencealert%' OR fc.url LIKE '%earth.com%'
       OR fc.url LIKE '%carbonbrief%' OR fc.url LIKE '%insideclimatenews%' OR fc.url LIKE '%grist%'
       OR fc.url LIKE '%treehugger%' OR fc.url LIKE '%e360.yale%' OR fc.url LIKE '%anthropocene%'
       OR fc.url LIKE '%hakaimagazine%' OR fc.url LIKE '%undark%' OR fc.url LIKE '%symmetrymagazine%'
       OR fc.url LIKE '%cerncourier%' OR fc.url LIKE '%sciencefriday%' OR fc.url LIKE '%radiolab%'
       OR fc.url LIKE '%waitbutwhy%'
    ON CONFLICT DO NOTHING;

    -- ============================================
    -- BUSINESS FEEDS (~60)
    -- ============================================
    INSERT INTO feed_catalog (url, title, description, site_url, subscriber_count, is_indie_human) VALUES
    ('https://feeds.bloomberg.com/markets/news.rss', 'Bloomberg Markets', 'Financial markets news', 'https://bloomberg.com', 1654, false),
    ('https://www.forbes.com/real-time/feed/', 'Forbes', 'Business news', 'https://forbes.com', 1432, false),
    ('https://fortune.com/feed/', 'Fortune', 'Business news and analysis', 'https://fortune.com', 1234, false),
    ('https://www.wsj.com/xml/rss/3_7085.xml', 'Wall Street Journal', 'Business and finance', 'https://wsj.com', 1876, false),
    ('https://www.ft.com/?format=rss', 'Financial Times', 'Global business news', 'https://ft.com', 1543, false),
    ('https://www.economist.com/business/rss.xml', 'Economist Business', 'Business coverage', 'https://economist.com', 1098, false),
    ('https://feeds.marketwatch.com/marketwatch/topstories/', 'MarketWatch', 'Stock market news', 'https://marketwatch.com', 987, false),
    ('https://www.cnbc.com/id/100003114/device/rss/rss.html', 'CNBC', 'Business news network', 'https://cnbc.com', 1234, false),
    ('https://www.businessinsider.com/rss', 'Business Insider', 'Business news', 'https://businessinsider.com', 1098, false),
    ('https://qz.com/feed/', 'Quartz', 'Global economy news', 'https://qz.com', 876, false),
    ('https://hbr.org/feed', 'Harvard Business Review', 'Management insights', 'https://hbr.org', 1432, false),
    ('https://www.inc.com/rss/', 'Inc.', 'Entrepreneurship news', 'https://inc.com', 876, false),
    ('https://www.entrepreneur.com/feed', 'Entrepreneur', 'Startup and business', 'https://entrepreneur.com', 765, false),
    ('https://www.fastcompany.com/feed', 'Fast Company', 'Business innovation', 'https://fastcompany.com', 987, false),
    ('https://www.wired.com/feed/category/business/latest/rss', 'WIRED Business', 'Tech business', 'https://wired.com/category/business', 765, false),
    ('https://a]6z.com/feed/', 'Andreessen Horowitz', 'VC insights', 'https://a16z.com', 1234, false),
    ('https://news.crunchbase.com/feed/', 'Crunchbase News', 'Startup funding news', 'https://news.crunchbase.com', 876, false),
    ('https://sifted.eu/feed/', 'Sifted', 'European startup news', 'https://sifted.eu', 654, false),
    ('https://www.cbinsights.com/research/feed/', 'CB Insights', 'Tech market intelligence', 'https://cbinsights.com', 765, false),
    ('https://pitchbook.com/feed/news.rss', 'PitchBook', 'Private equity news', 'https://pitchbook.com', 654, false),
    ('https://www.sequoiacap.com/feed/', 'Sequoia Capital', 'VC perspectives', 'https://sequoiacap.com', 543, false),
    ('https://www.ycombinator.com/blog/rss/', 'Y Combinator Blog', 'Startup advice', 'https://ycombinator.com/blog', 987, false),
    ('https://firstround.com/review/feed.xml', 'First Round Review', 'Startup lessons', 'https://firstround.com/review', 876, false),
    ('https://www.nfx.com/feed', 'NFX', 'Network effects insights', 'https://nfx.com', 654, false),
    ('https://www.bothsidesofthetable.com/feed/', 'Both Sides of the Table', 'VC perspective', 'https://bothsidesofthetable.com', 765, true),
    ('https://avc.com/feed/', 'AVC', 'Fred Wilson VC blog', 'https://avc.com', 987, true),
    ('https://cdixon.org/feed', 'cdixon', 'Chris Dixon blog', 'https://cdixon.org', 654, true),
    ('https://sethgodin.typepad.com/seths_blog/atom.xml', 'Seth Godin', 'Marketing and ideas', 'https://seths.blog', 1432, true),
    ('https://nav.al/feed', 'Naval', 'Naval Ravikant thoughts', 'https://nav.al', 876, true),
    ('https://paulgraham.com/rss.html', 'Paul Graham Essays', 'Startup essays', 'https://paulgraham.com', 1654, true),
    ('https://www.eugenewei.com/feed', 'Remains of the Day', 'Eugene Wei on tech', 'https://eugenewei.com', 765, true),
    ('https://www.ben-evans.com/benedictevans/rss.xml', 'Benedict Evans', 'Tech and media analysis', 'https://ben-evans.com', 987, true),
    ('https://www.matthewball.vc/feed', 'MatthewBall.vc', 'Media and tech strategy', 'https://matthewball.vc', 654, true),
    ('https://www.acquired.fm/feed.xml', 'Acquired', 'Tech business podcast', 'https://acquired.fm', 876, false),
    ('https://www.joincolossus.com/feed', 'Invest Like the Best', 'Business podcast', 'https://joincolossus.com', 765, false),
    ('https://www.theinformation.com/feed', 'The Information', 'Tech business news', 'https://theinformation.com', 654, false),
    ('https://seekingalpha.com/feed.xml', 'Seeking Alpha', 'Investment news', 'https://seekingalpha.com', 876, false),
    ('https://www.fool.com/feeds/index.aspx', 'Motley Fool', 'Investment advice', 'https://fool.com', 987, false),
    ('https://www.investopedia.com/feedbuilder/feed/getfeed?feedName=rss_headline', 'Investopedia', 'Financial education', 'https://investopedia.com', 765, false),
    ('https://www.morningstar.com/feeds/rss', 'Morningstar', 'Investment research', 'https://morningstar.com', 654, false),
    ('https://www.zerohedge.com/feed', 'Zero Hedge', 'Financial commentary', 'https://zerohedge.com', 543, false),
    ('https://wolfstreet.com/feed/', 'Wolf Street', 'Economics blog', 'https://wolfstreet.com', 543, true),
    ('https://www.calculatedriskblog.com/feeds/posts/default', 'Calculated Risk', 'Economics blog', 'https://calculatedriskblog.com', 654, true),
    ('https://www.nakedcapitalism.com/feed', 'Naked Capitalism', 'Finance and economics', 'https://nakedcapitalism.com', 543, false),
    ('https://marginalrevolution.com/feed', 'Marginal Revolution', 'Economics blog', 'https://marginalrevolution.com', 987, true),
    ('https://conversableeconomist.blogspot.com/feeds/posts/default', 'Conversable Economist', 'Economics commentary', 'https://conversableeconomist.com', 432, true),
    ('https://www.themoneyillusion.com/feed/', 'The Money Illusion', 'Monetary economics', 'https://themoneyillusion.com', 432, true),
    ('https://noahpinion.substack.com/feed', 'Noahpinion', 'Economics and policy', 'https://noahpinion.substack.com', 876, true),
    ('https://mattstoller.substack.com/feed', 'BIG by Matt Stoller', 'Monopoly power', 'https://mattstoller.substack.com', 765, true),
    ('https://www.slowboring.com/feed', 'Slow Boring', 'Matt Yglesias on policy', 'https://slowboring.com', 654, true),
    ('https://www.project-syndicate.org/rss', 'Project Syndicate', 'Global commentary', 'https://project-syndicate.org', 765, false),
    ('https://www.foreignaffairs.com/rss.xml', 'Foreign Affairs', 'International relations', 'https://foreignaffairs.com', 654, false),
    ('https://www.brookings.edu/feed/', 'Brookings Institution', 'Policy research', 'https://brookings.edu', 543, false),
    ('https://www.cato.org/rss.xml', 'Cato Institute', 'Libertarian policy', 'https://cato.org', 432, false),
    ('https://www.aei.org/feed/', 'American Enterprise Institute', 'Conservative policy', 'https://aei.org', 432, false),
    ('https://www.heritage.org/rss.xml', 'Heritage Foundation', 'Conservative policy', 'https://heritage.org', 432, false),
    ('https://www.cbpp.org/rss.xml', 'Center on Budget and Policy', 'Progressive fiscal policy', 'https://cbpp.org', 398, false),
    ('https://www.epi.org/feed/', 'Economic Policy Institute', 'Labor economics', 'https://epi.org', 387, false)
    ON CONFLICT (url) DO UPDATE SET subscriber_count = EXCLUDED.subscriber_count;

    -- Link business feeds to category
    INSERT INTO feed_catalog_categories (feed_catalog_id, category_id)
    SELECT fc.id, business_id FROM feed_catalog fc
    WHERE fc.url LIKE '%bloomberg%' OR fc.url LIKE '%forbes%' OR fc.url LIKE '%fortune%'
       OR fc.url LIKE '%wsj%' OR fc.url LIKE '%ft.com%' OR fc.url LIKE '%economist%business%'
       OR fc.url LIKE '%marketwatch%' OR fc.url LIKE '%cnbc%' OR fc.url LIKE '%businessinsider%'
       OR fc.url LIKE '%qz.com%' OR fc.url LIKE '%hbr.org%' OR fc.url LIKE '%inc.com%'
       OR fc.url LIKE '%entrepreneur%' OR fc.url LIKE '%fastcompany%' OR fc.url LIKE '%a16z%'
       OR fc.url LIKE '%crunchbase%' OR fc.url LIKE '%sifted%' OR fc.url LIKE '%cbinsights%'
       OR fc.url LIKE '%pitchbook%' OR fc.url LIKE '%sequoia%' OR fc.url LIKE '%ycombinator%blog%'
       OR fc.url LIKE '%firstround%' OR fc.url LIKE '%nfx%' OR fc.url LIKE '%bothsides%'
       OR fc.url LIKE '%avc.com%' OR fc.url LIKE '%cdixon%' OR fc.url LIKE '%sethgodin%'
       OR fc.url LIKE '%nav.al%' OR fc.url LIKE '%paulgraham%' OR fc.url LIKE '%eugenewei%'
       OR fc.url LIKE '%ben-evans%' OR fc.url LIKE '%matthewball%' OR fc.url LIKE '%acquired.fm%'
       OR fc.url LIKE '%colossus%' OR fc.url LIKE '%theinformation%' OR fc.url LIKE '%seekingalpha%'
       OR fc.url LIKE '%fool.com%' OR fc.url LIKE '%investopedia%' OR fc.url LIKE '%morningstar%'
       OR fc.url LIKE '%zerohedge%' OR fc.url LIKE '%wolfstreet%' OR fc.url LIKE '%calculatedrisk%'
       OR fc.url LIKE '%nakedcapitalism%' OR fc.url LIKE '%marginalrevolution%' OR fc.url LIKE '%conversable%'
       OR fc.url LIKE '%moneyillusion%' OR fc.url LIKE '%noahpinion%' OR fc.url LIKE '%mattstoller%'
       OR fc.url LIKE '%slowboring%' OR fc.url LIKE '%project-syndicate%' OR fc.url LIKE '%foreignaffairs%'
       OR fc.url LIKE '%brookings%' OR fc.url LIKE '%cato.org%' OR fc.url LIKE '%aei.org%'
       OR fc.url LIKE '%heritage.org%' OR fc.url LIKE '%cbpp.org%' OR fc.url LIKE '%epi.org%'
    ON CONFLICT DO NOTHING;

    -- ============================================
    -- CULTURE FEEDS (~55)
    -- ============================================
    INSERT INTO feed_catalog (url, title, description, site_url, subscriber_count, is_indie_human) VALUES
    ('https://www.newyorker.com/feed/culture', 'New Yorker Culture', 'Arts and culture', 'https://newyorker.com/culture', 987, false),
    ('https://www.theatlantic.com/feed/channel/entertainment/', 'Atlantic Entertainment', 'Culture coverage', 'https://theatlantic.com/entertainment', 765, false),
    ('https://www.vulture.com/rss/index.xml', 'Vulture', 'Entertainment and culture', 'https://vulture.com', 876, false),
    ('https://www.avclub.com/rss', 'The A.V. Club', 'Pop culture', 'https://avclub.com', 765, false),
    ('https://www.theparisreview.org/feed/', 'The Paris Review', 'Literary magazine', 'https://theparisreview.org', 654, false),
    ('https://lithub.com/feed/', 'Literary Hub', 'Book culture', 'https://lithub.com', 765, false),
    ('https://electricliterature.com/feed/', 'Electric Literature', 'Literary magazine', 'https://electricliterature.com', 543, false),
    ('https://www.lrb.co.uk/feed', 'London Review of Books', 'Literary criticism', 'https://lrb.co.uk', 654, false),
    ('https://www.nybooks.com/feed/', 'NY Review of Books', 'Book reviews', 'https://nybooks.com', 765, false),
    ('https://thebaffler.com/feed', 'The Baffler', 'Cultural criticism', 'https://thebaffler.com', 543, false),
    ('https://nplusonemag.com/feed/', 'n+1', 'Literary magazine', 'https://nplusonemag.com', 432, false),
    ('https://www.guernicamag.com/feed/', 'Guernica', 'Art and politics', 'https://guernicamag.com', 398, false),
    ('https://themillions.com/feed', 'The Millions', 'Book culture', 'https://themillions.com', 543, false),
    ('https://www.brainpickings.org/feed/', 'The Marginalian', 'Maria Popova cultural writing', 'https://themarginalian.org', 1234, true),
    ('https://austinkleon.com/feed/', 'Austin Kleon', 'Creativity and art', 'https://austinkleon.com', 876, true),
    ('https://www.thecut.com/rss/index.xml', 'The Cut', 'Fashion and culture', 'https://thecut.com', 765, false),
    ('https://www.refinery29.com/rss.xml', 'Refinery29', 'Lifestyle and culture', 'https://refinery29.com', 654, false),
    ('https://www.bonappetit.com/feed/rss', 'Bon Appetit', 'Food and culture', 'https://bonappetit.com', 987, false),
    ('https://www.seriouseats.com/feeds/all', 'Serious Eats', 'Food writing', 'https://seriouseats.com', 876, false),
    ('https://www.eater.com/rss/index.xml', 'Eater', 'Food news', 'https://eater.com', 765, false),
    ('https://www.foodandwine.com/feeds/all', 'Food & Wine', 'Food and drink', 'https://foodandwine.com', 654, false),
    ('https://www.saveur.com/feed/', 'Saveur', 'Food culture', 'https://saveur.com', 543, false),
    ('https://smittenkitchen.com/feed/', 'Smitten Kitchen', 'Recipe blog', 'https://smittenkitchen.com', 1098, true),
    ('https://www.101cookbooks.com/feed', '101 Cookbooks', 'Healthy recipes', 'https://101cookbooks.com', 765, true),
    ('https://www.davidlebovitz.com/feed/', 'David Lebovitz', 'Paris food blog', 'https://davidlebovitz.com', 654, true),
    ('https://www.architecturaldigest.com/feed/rss', 'Architectural Digest', 'Design and architecture', 'https://architecturaldigest.com', 876, false),
    ('https://www.dezeen.com/feed/', 'Dezeen', 'Architecture and design', 'https://dezeen.com', 987, false),
    ('https://www.designboom.com/feed/', 'Designboom', 'Design news', 'https://designboom.com', 765, false),
    ('https://www.curbed.com/rss/index.xml', 'Curbed', 'Design and real estate', 'https://curbed.com', 654, false),
    ('https://www.core77.com/rss', 'Core77', 'Industrial design', 'https://core77.com', 543, false),
    ('https://www.itsnicethat.com/rss', 'It''s Nice That', 'Creative inspiration', 'https://itsnicethat.com', 765, false),
    ('https://www.creativebloq.com/feed', 'Creative Bloq', 'Creative design', 'https://creativebloq.com', 654, false),
    ('https://www.fastcompany.com/section/design/rss', 'Fast Company Design', 'Design news', 'https://fastcompany.com/design', 543, false),
    ('https://eyeondesign.aiga.org/feed/', 'AIGA Eye on Design', 'Graphic design', 'https://eyeondesign.aiga.org', 654, false),
    ('https://www.wallpaper.com/rss', 'Wallpaper*', 'Design lifestyle', 'https://wallpaper.com', 543, false),
    ('https://www.dwell.com/feed', 'Dwell', 'Modern home design', 'https://dwell.com', 654, false),
    ('https://www.apartmenttherapy.com/main.rss', 'Apartment Therapy', 'Home and living', 'https://apartmenttherapy.com', 765, false),
    ('https://www.remodelista.com/rss', 'Remodelista', 'Home design', 'https://remodelista.com', 543, false),
    ('https://www.longreads.com/feed/', 'Longreads', 'Long-form journalism', 'https://longreads.com', 765, false),
    ('https://www.theringer.com/rss/index.xml', 'The Ringer', 'Pop culture and sports', 'https://theringer.com', 654, false),
    ('https://pitchfork.com/feed/feed-news/rss', 'Pitchfork News', 'Music news', 'https://pitchfork.com', 876, false),
    ('https://www.stereogum.com/feed/', 'Stereogum', 'Music blog', 'https://stereogum.com', 654, false),
    ('https://consequenceofsound.net/feed/', 'Consequence of Sound', 'Music news', 'https://consequence.net', 543, false),
    ('https://www.nme.com/feed', 'NME', 'Music and culture', 'https://nme.com', 654, false),
    ('https://www.rollingstone.com/feed/', 'Rolling Stone', 'Music and culture', 'https://rollingstone.com', 987, false),
    ('https://www.billboard.com/feed/', 'Billboard', 'Music industry', 'https://billboard.com', 765, false),
    ('https://www.spin.com/feed/', 'Spin', 'Music magazine', 'https://spin.com', 543, false),
    ('https://daily.bandcamp.com/feed', 'Bandcamp Daily', 'Independent music', 'https://daily.bandcamp.com', 654, false),
    ('https://ra.co/feed', 'Resident Advisor', 'Electronic music', 'https://ra.co', 543, false),
    ('https://www.openculture.com/feed', 'Open Culture', 'Free cultural media', 'https://openculture.com', 876, false),
    ('https://hyperallergic.com/feed/', 'Hyperallergic', 'Art criticism', 'https://hyperallergic.com', 654, false),
    ('https://artnet.com/news/feed/', 'Artnet News', 'Art world news', 'https://news.artnet.com', 543, false),
    ('https://www.artnews.com/feed/', 'ARTnews', 'Art magazine', 'https://artnews.com', 543, false)
    ON CONFLICT (url) DO UPDATE SET subscriber_count = EXCLUDED.subscriber_count;

    -- Link culture feeds to category
    INSERT INTO feed_catalog_categories (feed_catalog_id, category_id)
    SELECT fc.id, culture_id FROM feed_catalog fc
    WHERE fc.url LIKE '%newyorker%culture%' OR fc.url LIKE '%vulture%' OR fc.url LIKE '%avclub%'
       OR fc.url LIKE '%parisreview%' OR fc.url LIKE '%lithub%' OR fc.url LIKE '%electricliterature%'
       OR fc.url LIKE '%lrb.co.uk%' OR fc.url LIKE '%nybooks%' OR fc.url LIKE '%baffler%'
       OR fc.url LIKE '%nplusonemag%' OR fc.url LIKE '%guernicamag%' OR fc.url LIKE '%themillions%'
       OR fc.url LIKE '%brainpickings%' OR fc.url LIKE '%marginalian%' OR fc.url LIKE '%austinkleon%'
       OR fc.url LIKE '%thecut%' OR fc.url LIKE '%refinery29%' OR fc.url LIKE '%bonappetit%'
       OR fc.url LIKE '%seriouseats%' OR fc.url LIKE '%eater.com%' OR fc.url LIKE '%foodandwine%'
       OR fc.url LIKE '%saveur%' OR fc.url LIKE '%smittenkitchen%' OR fc.url LIKE '%101cookbooks%'
       OR fc.url LIKE '%davidlebovitz%' OR fc.url LIKE '%architecturaldigest%' OR fc.url LIKE '%dezeen%'
       OR fc.url LIKE '%designboom%' OR fc.url LIKE '%curbed%' OR fc.url LIKE '%core77%'
       OR fc.url LIKE '%itsnicethat%' OR fc.url LIKE '%creativebloq%' OR fc.url LIKE '%aiga%'
       OR fc.url LIKE '%wallpaper.com%' OR fc.url LIKE '%dwell.com%' OR fc.url LIKE '%apartmenttherapy%'
       OR fc.url LIKE '%remodelista%' OR fc.url LIKE '%longreads%' OR fc.url LIKE '%theringer%'
       OR fc.url LIKE '%pitchfork%' OR fc.url LIKE '%stereogum%' OR fc.url LIKE '%consequence%'
       OR fc.url LIKE '%nme.com%' OR fc.url LIKE '%rollingstone%' OR fc.url LIKE '%billboard%'
       OR fc.url LIKE '%spin.com%' OR fc.url LIKE '%bandcamp%' OR fc.url LIKE '%ra.co%'
       OR fc.url LIKE '%openculture%' OR fc.url LIKE '%hyperallergic%' OR fc.url LIKE '%artnet%'
       OR fc.url LIKE '%artnews%'
    ON CONFLICT DO NOTHING;

    -- ============================================
    -- SPORTS FEEDS (~50)
    -- ============================================
    INSERT INTO feed_catalog (url, title, description, site_url, subscriber_count, is_indie_human) VALUES
    ('https://www.espn.com/espn/rss/news', 'ESPN', 'Sports news network', 'https://espn.com', 1654, false),
    ('https://www.si.com/rss/si_topstories.rss', 'Sports Illustrated', 'Sports journalism', 'https://si.com', 1234, false),
    ('https://bleacherreport.com/articles/feed', 'Bleacher Report', 'Sports news', 'https://bleacherreport.com', 987, false),
    ('https://www.cbssports.com/rss/headlines/', 'CBS Sports', 'Sports coverage', 'https://cbssports.com', 876, false),
    ('https://www.nbcsports.com/rss.xml', 'NBC Sports', 'Sports news', 'https://nbcsports.com', 765, false),
    ('https://sports.yahoo.com/rss/', 'Yahoo Sports', 'Sports news', 'https://sports.yahoo.com', 876, false),
    ('https://www.foxsports.com/rss-feeds', 'Fox Sports', 'Sports coverage', 'https://foxsports.com', 765, false),
    ('https://theathletic.com/feed/', 'The Athletic', 'Premium sports journalism', 'https://theathletic.com', 1432, false),
    ('https://www.theguardian.com/uk/sport/rss', 'Guardian Sport', 'UK sports coverage', 'https://theguardian.com/sport', 654, false),
    ('https://feeds.bbci.co.uk/sport/rss.xml', 'BBC Sport', 'UK sports news', 'https://bbc.com/sport', 987, false),
    ('https://www.skysports.com/rss/12040', 'Sky Sports', 'UK sports', 'https://skysports.com', 765, false),
    ('https://www.nytimes.com/svc/collections/v1/publish/www.nytimes.com/section/sports/rss.xml', 'NYT Sports', 'Sports coverage', 'https://nytimes.com/section/sports', 654, false),
    ('https://www.washingtonpost.com/sports/?outputType=rss', 'Washington Post Sports', 'Sports news', 'https://washingtonpost.com/sports', 543, false),
    ('https://deadspin.com/rss', 'Deadspin', 'Sports and culture', 'https://deadspin.com', 654, false),
    ('https://defector.com/feed', 'Defector', 'Independent sports', 'https://defector.com', 765, false),
    ('https://www.sbnation.com/rss/index.xml', 'SB Nation', 'Sports fan community', 'https://sbnation.com', 876, false),
    ('https://ftw.usatoday.com/feed', 'For The Win', 'Sports entertainment', 'https://ftw.usatoday.com', 543, false),
    ('https://www.sportingnews.com/rss', 'Sporting News', 'Sports coverage', 'https://sportingnews.com', 654, false),
    ('https://www.nfl.com/rss/rsslanding?searchString=home', 'NFL.com', 'Football news', 'https://nfl.com', 987, false),
    ('https://www.nba.com/rss/nba_rss.xml', 'NBA.com', 'Basketball news', 'https://nba.com', 876, false),
    ('https://www.mlb.com/feeds/news/rss.xml', 'MLB.com', 'Baseball news', 'https://mlb.com', 765, false),
    ('https://www.nhl.com/rss/news.xml', 'NHL.com', 'Hockey news', 'https://nhl.com', 654, false),
    ('https://www.espnfc.com/rss', 'ESPN FC', 'Soccer news', 'https://espn.com/soccer', 765, false),
    ('https://www.goal.com/en/feeds/news', 'Goal.com', 'Soccer news', 'https://goal.com', 654, false),
    ('https://www.fourfourtwo.com/feeds/all', 'FourFourTwo', 'Soccer magazine', 'https://fourfourtwo.com', 543, false),
    ('https://www.skysports.com/rss/12691', 'Sky Sports Football', 'Premier League', 'https://skysports.com/football', 654, false),
    ('https://talksport.com/feed/', 'talkSPORT', 'Sports radio', 'https://talksport.com', 543, false),
    ('https://www.90min.com/posts.rss', '90min', 'Soccer content', 'https://90min.com', 432, false),
    ('https://www.golf.com/feed/', 'Golf.com', 'Golf news', 'https://golf.com', 543, false),
    ('https://www.pgatour.com/news.rss', 'PGA Tour', 'Golf tour news', 'https://pgatour.com', 432, false),
    ('https://www.tennis.com/feeds/rss', 'Tennis.com', 'Tennis news', 'https://tennis.com', 432, false),
    ('https://www.atptour.com/en/news.xml', 'ATP Tour', 'Tennis tour news', 'https://atptour.com', 398, false),
    ('https://www.formula1.com/content/fom-website/en/latest/all.xml', 'Formula 1', 'F1 racing', 'https://formula1.com', 765, false),
    ('https://www.motorsport.com/rss/all/news/', 'Motorsport.com', 'Racing news', 'https://motorsport.com', 654, false),
    ('https://www.autosport.com/rss/feed/all', 'Autosport', 'Motorsport news', 'https://autosport.com', 543, false),
    ('https://www.mmamania.com/rss/current', 'MMA Mania', 'MMA news', 'https://mmamania.com', 432, false),
    ('https://www.mmafighting.com/rss/current', 'MMA Fighting', 'MMA coverage', 'https://mmafighting.com', 543, false),
    ('https://www.bloodyelbow.com/rss/current', 'Bloody Elbow', 'MMA analysis', 'https://bloodyelbow.com', 432, false),
    ('https://www.espn.com/boxing/rss', 'ESPN Boxing', 'Boxing news', 'https://espn.com/boxing', 398, false),
    ('https://www.cyclingnews.com/rss/', 'Cycling News', 'Cycling coverage', 'https://cyclingnews.com', 432, false),
    ('https://www.velonews.com/feed/', 'VeloNews', 'Cycling magazine', 'https://velonews.com', 387, false),
    ('https://www.runnersworld.com/feed/', 'Runner''s World', 'Running magazine', 'https://runnersworld.com', 543, false),
    ('https://www.outsideonline.com/feed', 'Outside', 'Outdoor sports', 'https://outsideonline.com', 654, false),
    ('https://www.rei.com/blog/feed', 'REI Co-op Journal', 'Outdoor adventures', 'https://rei.com/blog', 432, false),
    ('https://gearjunkie.com/feed', 'GearJunkie', 'Outdoor gear', 'https://gearjunkie.com', 398, false),
    ('https://www.climbing.com/feed/', 'Climbing Magazine', 'Climbing news', 'https://climbing.com', 387, false),
    ('https://www.surfer.com/feed/', 'Surfer', 'Surfing magazine', 'https://surfer.com', 387, false),
    ('https://www.espn.com/college-football/rss/news', 'ESPN College Football', 'College football', 'https://espn.com/college-football', 654, false),
    ('https://www.espn.com/college-basketball/rss/news', 'ESPN College Basketball', 'College basketball', 'https://espn.com/college-basketball', 543, false)
    ON CONFLICT (url) DO UPDATE SET subscriber_count = EXCLUDED.subscriber_count;

    -- Link sports feeds to category
    INSERT INTO feed_catalog_categories (feed_catalog_id, category_id)
    SELECT fc.id, sports_id FROM feed_catalog fc
    WHERE fc.url LIKE '%espn%' OR fc.url LIKE '%si.com%' OR fc.url LIKE '%bleacherreport%'
       OR fc.url LIKE '%cbssports%' OR fc.url LIKE '%nbcsports%' OR fc.url LIKE '%sports.yahoo%'
       OR fc.url LIKE '%foxsports%' OR fc.url LIKE '%theathletic%' OR fc.url LIKE '%guardian%sport%'
       OR fc.url LIKE '%bbc%sport%' OR fc.url LIKE '%skysports%' OR fc.url LIKE '%nytimes%sports%'
       OR fc.url LIKE '%washingtonpost%sports%' OR fc.url LIKE '%deadspin%' OR fc.url LIKE '%defector%'
       OR fc.url LIKE '%sbnation%' OR fc.url LIKE '%ftw.usatoday%' OR fc.url LIKE '%sportingnews%'
       OR fc.url LIKE '%nfl.com%' OR fc.url LIKE '%nba.com%' OR fc.url LIKE '%mlb.com%'
       OR fc.url LIKE '%nhl.com%' OR fc.url LIKE '%espnfc%' OR fc.url LIKE '%goal.com%'
       OR fc.url LIKE '%fourfourtwo%' OR fc.url LIKE '%talksport%' OR fc.url LIKE '%90min%'
       OR fc.url LIKE '%golf.com%' OR fc.url LIKE '%pgatour%' OR fc.url LIKE '%tennis.com%'
       OR fc.url LIKE '%atptour%' OR fc.url LIKE '%formula1%' OR fc.url LIKE '%motorsport%'
       OR fc.url LIKE '%autosport%' OR fc.url LIKE '%mma%' OR fc.url LIKE '%boxing%'
       OR fc.url LIKE '%cycling%' OR fc.url LIKE '%velonews%' OR fc.url LIKE '%runnersworld%'
       OR fc.url LIKE '%outsideonline%' OR fc.url LIKE '%rei.com%' OR fc.url LIKE '%gearjunkie%'
       OR fc.url LIKE '%climbing%' OR fc.url LIKE '%surfer%' OR fc.url LIKE '%theringer%'
    ON CONFLICT DO NOTHING;

    -- ============================================
    -- ENTERTAINMENT FEEDS (~55)
    -- ============================================
    INSERT INTO feed_catalog (url, title, description, site_url, subscriber_count, is_indie_human) VALUES
    ('https://variety.com/feed/', 'Variety', 'Entertainment industry', 'https://variety.com', 1234, false),
    ('https://www.hollywoodreporter.com/feed/', 'Hollywood Reporter', 'Entertainment news', 'https://hollywoodreporter.com', 1098, false),
    ('https://deadline.com/feed/', 'Deadline', 'Hollywood news', 'https://deadline.com', 987, false),
    ('https://www.ew.com/feed/', 'Entertainment Weekly', 'Pop culture', 'https://ew.com', 876, false),
    ('https://www.indiewire.com/feed/', 'IndieWire', 'Independent film', 'https://indiewire.com', 765, false),
    ('https://www.slashfilm.com/feed/', 'SlashFilm', 'Movie news', 'https://slashfilm.com', 876, false),
    ('https://screenrant.com/feed/', 'Screen Rant', 'Movies and TV', 'https://screenrant.com', 765, false),
    ('https://collider.com/feed/', 'Collider', 'Entertainment news', 'https://collider.com', 654, false),
    ('https://www.comingsoon.net/feed', 'ComingSoon', 'Movie news', 'https://comingsoon.net', 543, false),
    ('https://www.rottentomatoes.com/feeds/news', 'Rotten Tomatoes', 'Movie reviews', 'https://rottentomatoes.com', 987, false),
    ('https://www.imdb.com/rss/top', 'IMDb', 'Movie database news', 'https://imdb.com', 1098, false),
    ('https://www.rogerebert.com/feed', 'RogerEbert.com', 'Film criticism', 'https://rogerebert.com', 876, false),
    ('https://filmschoolrejects.com/feed/', 'Film School Rejects', 'Film analysis', 'https://filmschoolrejects.com', 654, false),
    ('https://www.thewrap.com/feed/', 'The Wrap', 'Entertainment business', 'https://thewrap.com', 654, false),
    ('https://www.cinemablend.com/rss_index.php', 'CinemaBlend', 'Movies and TV', 'https://cinemablend.com', 543, false),
    ('https://birthmoviesdeath.com/feed', 'Birth.Movies.Death', 'Film culture', 'https://birthmoviesdeath.com', 543, false),
    ('https://tvline.com/feed/', 'TVLine', 'TV news', 'https://tvline.com', 765, false),
    ('https://www.tvguide.com/feed/', 'TV Guide', 'Television guide', 'https://tvguide.com', 654, false),
    ('https://www.denofgeek.com/feed/', 'Den of Geek', 'Geek culture', 'https://denofgeek.com', 654, false),
    ('https://io9.gizmodo.com/rss', 'io9', 'Science fiction', 'https://io9.gizmodo.com', 876, false),
    ('https://www.syfy.com/syfywire/feed', 'SYFY Wire', 'Sci-fi news', 'https://syfy.com', 543, false),
    ('https://www.tor.com/feed/', 'Tor.com', 'Science fiction and fantasy', 'https://tor.com', 765, false),
    ('https://www.ign.com/rss/articles', 'IGN', 'Gaming and entertainment', 'https://ign.com', 1234, false),
    ('https://www.gamespot.com/feeds/news/', 'GameSpot', 'Video game news', 'https://gamespot.com', 987, false),
    ('https://kotaku.com/rss', 'Kotaku', 'Gaming culture', 'https://kotaku.com', 876, false),
    ('https://www.polygon.com/rss/index.xml', 'Polygon', 'Gaming and entertainment', 'https://polygon.com', 987, false),
    ('https://www.eurogamer.net/feed', 'Eurogamer', 'European gaming', 'https://eurogamer.net', 765, false),
    ('https://www.rockpapershotgun.com/feed', 'Rock Paper Shotgun', 'PC gaming', 'https://rockpapershotgun.com', 654, false),
    ('https://www.pcgamer.com/rss/', 'PC Gamer', 'PC gaming news', 'https://pcgamer.com', 876, false),
    ('https://www.gamesradar.com/rss/', 'GamesRadar+', 'Gaming news', 'https://gamesradar.com', 654, false),
    ('https://www.destructoid.com/feed/', 'Destructoid', 'Gaming blog', 'https://destructoid.com', 543, false),
    ('https://www.dualshockers.com/feed/', 'DualShockers', 'Gaming news', 'https://dualshockers.com', 432, false),
    ('https://www.nintendolife.com/feeds/latest', 'Nintendo Life', 'Nintendo news', 'https://nintendolife.com', 654, false),
    ('https://www.pushsquare.com/feeds/latest', 'Push Square', 'PlayStation news', 'https://pushsquare.com', 543, false),
    ('https://www.purexbox.com/feeds/latest', 'Pure Xbox', 'Xbox news', 'https://purexbox.com', 432, false),
    ('https://www.vg247.com/feed/', 'VG247', 'Video game news', 'https://vg247.com', 543, false),
    ('https://www.gamedeveloper.com/rss.xml', 'Game Developer', 'Game dev industry', 'https://gamedeveloper.com', 654, false),
    ('https://www.animenewsnetwork.com/all/rss.xml', 'Anime News Network', 'Anime news', 'https://animenewsnetwork.com', 765, false),
    ('https://www.crunchyroll.com/feed', 'Crunchyroll', 'Anime streaming', 'https://crunchyroll.com', 654, false),
    ('https://www.cbr.com/feed/', 'CBR', 'Comics and entertainment', 'https://cbr.com', 765, false),
    ('https://bleedingcool.com/feed/', 'Bleeding Cool', 'Comics and pop culture', 'https://bleedingcool.com', 543, false),
    ('https://www.comicbookresources.com/feed', 'Comic Book Resources', 'Comics news', 'https://cbr.com', 654, false),
    ('https://www.newsarama.com/feed', 'Newsarama', 'Comics news', 'https://newsarama.com', 543, false),
    ('https://www.giantfreakinrobot.com/feed', 'Giant Freakin Robot', 'Sci-fi entertainment', 'https://giantfreakinrobot.com', 432, false),
    ('https://movieweb.com/feed/', 'MovieWeb', 'Movie news', 'https://movieweb.com', 543, false),
    ('https://www.joblo.com/feed/', 'JoBlo', 'Movie news', 'https://joblo.com', 432, false),
    ('https://www.firstshowing.net/feed/', 'FirstShowing.net', 'Movie news', 'https://firstshowing.net', 398, false),
    ('https://www.empireonline.com/feed/', 'Empire', 'Film magazine', 'https://empireonline.com', 654, false),
    ('https://www.totalfilm.com/feed', 'Total Film', 'Film magazine', 'https://totalfilm.com', 543, false),
    ('https://www.themarysue.com/feed/', 'The Mary Sue', 'Geek culture', 'https://themarysue.com', 543, false),
    ('https://nerdist.com/feed/', 'Nerdist', 'Geek culture', 'https://nerdist.com', 654, false),
    ('https://geektyrant.com/feed', 'GeekTyrant', 'Geek news', 'https://geektyrant.com', 432, false),
    ('https://www.slashgear.com/feed/', 'SlashGear', 'Tech entertainment', 'https://slashgear.com', 543, false)
    ON CONFLICT (url) DO UPDATE SET subscriber_count = EXCLUDED.subscriber_count;

    -- Link entertainment feeds to category
    INSERT INTO feed_catalog_categories (feed_catalog_id, category_id)
    SELECT fc.id, entertainment_id FROM feed_catalog fc
    WHERE fc.url LIKE '%variety%' OR fc.url LIKE '%hollywoodreporter%' OR fc.url LIKE '%deadline%'
       OR fc.url LIKE '%ew.com%' OR fc.url LIKE '%indiewire%' OR fc.url LIKE '%slashfilm%'
       OR fc.url LIKE '%screenrant%' OR fc.url LIKE '%collider%' OR fc.url LIKE '%comingsoon%'
       OR fc.url LIKE '%rottentomatoes%' OR fc.url LIKE '%imdb%' OR fc.url LIKE '%rogerebert%'
       OR fc.url LIKE '%filmschoolrejects%' OR fc.url LIKE '%thewrap%' OR fc.url LIKE '%cinemablend%'
       OR fc.url LIKE '%birthmoviesdeath%' OR fc.url LIKE '%tvline%' OR fc.url LIKE '%tvguide%'
       OR fc.url LIKE '%denofgeek%' OR fc.url LIKE '%io9%' OR fc.url LIKE '%syfy%'
       OR fc.url LIKE '%tor.com%' OR fc.url LIKE '%ign.com%' OR fc.url LIKE '%gamespot%'
       OR fc.url LIKE '%kotaku%' OR fc.url LIKE '%polygon%' OR fc.url LIKE '%eurogamer%'
       OR fc.url LIKE '%rockpapershotgun%' OR fc.url LIKE '%pcgamer%' OR fc.url LIKE '%gamesradar%'
       OR fc.url LIKE '%destructoid%' OR fc.url LIKE '%dualshockers%' OR fc.url LIKE '%nintendolife%'
       OR fc.url LIKE '%pushsquare%' OR fc.url LIKE '%purexbox%' OR fc.url LIKE '%vg247%'
       OR fc.url LIKE '%gamedeveloper%' OR fc.url LIKE '%animenewsnetwork%' OR fc.url LIKE '%crunchyroll%'
       OR fc.url LIKE '%cbr.com%' OR fc.url LIKE '%bleedingcool%' OR fc.url LIKE '%comicbook%'
       OR fc.url LIKE '%newsarama%' OR fc.url LIKE '%giantfreakin%' OR fc.url LIKE '%movieweb%'
       OR fc.url LIKE '%joblo%' OR fc.url LIKE '%firstshowing%' OR fc.url LIKE '%empireonline%'
       OR fc.url LIKE '%totalfilm%' OR fc.url LIKE '%themarysue%' OR fc.url LIKE '%nerdist%'
       OR fc.url LIKE '%geektyrant%' OR fc.url LIKE '%slashgear%'
    ON CONFLICT DO NOTHING;

    -- ============================================
    -- INDIE BLOGS (~60)
    -- ============================================
    INSERT INTO feed_catalog (url, title, description, site_url, subscriber_count, is_indie_human) VALUES
    ('https://simonwillison.net/atom/everything/', 'Simon Willison', 'Web development and AI', 'https://simonwillison.net', 1432, true),
    ('https://www.kalzumeus.com/feed/', 'Kalzumeus', 'Patrick McKenzie on business', 'https://kalzumeus.com', 1234, true),
    ('https://www.joelonsoftware.com/feed/', 'Joel on Software', 'Software development insights', 'https://joelonsoftware.com', 1123, true),
    ('https://blog.codinghorror.com/rss/', 'Coding Horror', 'Jeff Atwood on programming', 'https://codinghorror.com', 1432, true),
    ('https://jvns.ca/atom.xml', 'Julia Evans', 'Programming zines and learning', 'https://jvns.ca', 1456, true),
    ('https://rachelbythebay.com/w/atom.xml', 'rachelbythebay', 'Systems programming stories', 'https://rachelbythebay.com', 876, true),
    ('https://danluu.com/atom.xml', 'Dan Luu', 'Programming and hardware', 'https://danluu.com', 987, true),
    ('https://blog.pragmaticengineer.com/rss/', 'Pragmatic Engineer', 'Software engineering', 'https://blog.pragmaticengineer.com', 1543, true),
    ('https://overreacted.io/rss.xml', 'Overreacted', 'Dan Abramov on React', 'https://overreacted.io', 1234, true),
    ('https://kentcdodds.com/blog/rss.xml', 'Kent C. Dodds', 'JavaScript and testing', 'https://kentcdodds.com', 987, true),
    ('https://www.swyx.io/rss.xml', 'swyx.io', 'Developer experience', 'https://swyx.io', 765, true),
    ('https://lethain.com/feeds/', 'Irrational Exuberance', 'Will Larson on engineering', 'https://lethain.com', 876, true),
    ('https://charity.wtf/feed/', 'charity.wtf', 'Charity Majors on engineering', 'https://charity.wtf', 654, true),
    ('https://www.benkuhn.net/index.xml', 'Ben Kuhn', 'Software and life', 'https://benkuhn.net', 543, true),
    ('https://thume.ca/atom.xml', 'Tristan Hume', 'Programming and research', 'https://thume.ca', 432, true),
    ('https://eli.thegreenplace.net/feeds/all.atom.xml', 'Eli Bendersky', 'Programming and math', 'https://eli.thegreenplace.net', 654, true),
    ('https://ciechanow.ski/atom.xml', 'Bartosz Ciechanowski', 'Interactive explanations', 'https://ciechanow.ski', 1234, true),
    ('https://www.hillelwayne.com/index.xml', 'Hillel Wayne', 'Formal methods', 'https://hillelwayne.com', 543, true),
    ('https://fasterthanli.me/index.xml', 'fasterthanlime', 'Rust and systems', 'https://fasterthanli.me', 876, true),
    ('https://matklad.github.io/feed.xml', 'matklad', 'Rust and dev tools', 'https://matklad.github.io', 654, true),
    ('https://www.brandons.me/rss.xml', 'Brandon Smith', 'Functional programming', 'https://brandons.me', 432, true),
    ('https://www.scattered-thoughts.net/atom.xml', 'scattered thoughts', 'Jamie Brandon', 'https://scattered-thoughts.net', 398, true),
    ('https://mcfunley.com/feed', 'Dan McKinley', 'Engineering management', 'https://mcfunley.com', 543, true),
    ('https://www.evanmiller.org/feed.xml', 'Evan Miller', 'Statistics and programming', 'https://evanmiller.org', 432, true),
    ('https://ntietz.com/atom.xml', 'ntietz', 'Software engineering', 'https://ntietz.com', 387, true),
    ('https://ludic.mataroa.blog/rss/', 'Ludicity', 'Tech industry criticism', 'https://ludic.mataroa.blog', 654, true),
    ('https://www.lesswrong.com/feed.xml', 'LessWrong', 'Rationality community', 'https://lesswrong.com', 987, false),
    ('https://slatestarcodex.com/feed/', 'Slate Star Codex', 'Rationalist blog', 'https://slatestarcodex.com', 1098, true),
    ('https://astralcodexten.substack.com/feed', 'Astral Codex Ten', 'Scott Alexander', 'https://astralcodexten.com', 1234, true),
    ('https://gwern.net/feed', 'Gwern', 'Essays and research', 'https://gwern.net', 876, true),
    ('https://putanumonit.com/feed/', 'Putanumonit', 'Jacob Falkovich', 'https://putanumonit.com', 543, true),
    ('https://www.ribbonfarm.com/feed/', 'Ribbonfarm', 'Venkatesh Rao', 'https://ribbonfarm.com', 654, true),
    ('https://meltingasphalt.com/feed/', 'Melting Asphalt', 'Kevin Simler', 'https://meltingasphalt.com', 543, true),
    ('https://www.cold-takes.com/rss/', 'Cold Takes', 'Holden Karnofsky', 'https://cold-takes.com', 654, true),
    ('https://www.overcomingbias.com/feed', 'Overcoming Bias', 'Robin Hanson', 'https://overcomingbias.com', 543, true),
    ('https://samkriss.com/feed/', 'Sam Kriss', 'Cultural criticism', 'https://samkriss.com', 432, true),
    ('https://freddiedeboer.substack.com/feed', 'Freddie deBoer', 'Cultural commentary', 'https://freddiedeboer.substack.com', 876, true),
    ('https://www.platform.org/atom.xml', 'Robin Sloan', 'Writing and technology', 'https://robinsloan.com', 765, true),
    ('https://craigmod.com/rss/', 'Craig Mod', 'Walking, books, photography', 'https://craigmod.com', 654, true),
    ('https://www.themarginalian.org/feed/', 'The Marginalian', 'Maria Popova', 'https://themarginalian.org', 1234, true),
    ('https://moretothat.com/feed/', 'More To That', 'Illustrated essays', 'https://moretothat.com', 876, true),
    ('https://waitbutwhy.com/feed', 'Wait But Why', 'Tim Urban explainers', 'https://waitbutwhy.com', 1543, true),
    ('https://www.collaborativefund.com/blog/feed/', 'Collab Fund', 'Morgan Housel essays', 'https://collaborativefund.com', 987, false),
    ('https://seths.blog/feed/', 'Seth Godin', 'Daily insights', 'https://seths.blog', 1432, true),
    ('https://om.co/feed/', 'Om Malik', 'Tech and life', 'https://om.co', 765, true),
    ('https://ma.tt/feed/', 'Matt Mullenweg', 'WordPress founder', 'https://ma.tt', 654, true),
    ('https://www.37signals.com/feed/', '37signals', 'Basecamp team', 'https://37signals.com', 876, false),
    ('https://chriscoyier.net/feed/', 'Chris Coyier', 'Web development', 'https://chriscoyier.net', 654, true),
    ('https://manuelmoreale.com/feed/rss', 'Manu Moreale', 'Web and design', 'https://manuelmoreale.com', 432, true),
    ('https://stephango.com/feed', 'Steph Ango', 'Design and tools', 'https://stephango.com', 543, true),
    ('https://matthiasott.com/rss', 'Matthias Ott', 'Design and web', 'https://matthiasott.com', 432, true),
    ('https://www.taniarascia.com/rss.xml', 'Tania Rascia', 'Web development tutorials', 'https://taniarascia.com', 765, true),
    ('https://macwright.com/rss.xml', 'Tom MacWright', 'Maps and web', 'https://macwright.com', 654, true),
    ('https://blog.jim-nielsen.com/feed.xml', 'Jim Nielsen', 'Design and development', 'https://blog.jim-nielsen.com', 543, true),
    ('https://pxlnv.com/feed/', 'Pixel Envy', 'Nick Heer on tech', 'https://pxlnv.com', 543, true),
    ('https://birchtree.me/rss/', 'BirchTree', 'Matt Birchler on Apple', 'https://birchtree.me', 432, true),
    ('https://512pixels.net/feed/', '512 Pixels', 'Stephen Hackett', 'https://512pixels.net', 543, true),
    ('https://sixcolors.com/feed/', 'Six Colors', 'Jason Snell on Apple', 'https://sixcolors.com', 765, true),
    ('https://hypercritical.co/feeds/main', 'Hypercritical', 'John Siracusa', 'https://hypercritical.co', 654, true)
    ON CONFLICT (url) DO UPDATE SET subscriber_count = EXCLUDED.subscriber_count, is_indie_human = EXCLUDED.is_indie_human;

    -- Link indie blogs to category
    INSERT INTO feed_catalog_categories (feed_catalog_id, category_id)
    SELECT fc.id, indie_id FROM feed_catalog fc
    WHERE fc.is_indie_human = true
    ON CONFLICT DO NOTHING;

    -- Also link indie tech blogs to tech category
    INSERT INTO feed_catalog_categories (feed_catalog_id, category_id)
    SELECT fc.id, tech_id FROM feed_catalog fc
    WHERE fc.is_indie_human = true
    AND (fc.url LIKE '%jvns%' OR fc.url LIKE '%codinghorror%' OR fc.url LIKE '%danluu%'
      OR fc.url LIKE '%pragmaticengineer%' OR fc.url LIKE '%overreacted%' OR fc.url LIKE '%kentcdodds%'
      OR fc.url LIKE '%simonwillison%' OR fc.url LIKE '%kalzumeus%' OR fc.url LIKE '%joelonsoftware%'
      OR fc.url LIKE '%fasterthanli%' OR fc.url LIKE '%matklad%' OR fc.url LIKE '%ciechanow%')
    ON CONFLICT DO NOTHING;

END $$;

-- Output count
SELECT
    'Total feeds seeded: ' || COUNT(*) as result
FROM feed_catalog;
