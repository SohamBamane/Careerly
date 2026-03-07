// services/youtube.js - YouTube Data API v3 Service
const axios = require('axios');

const YOUTUBE_API_KEY = process.env.YOUTUBE_API_KEY;
const YOUTUBE_BASE = 'https://www.googleapis.com/youtube/v3';

if (!YOUTUBE_API_KEY) {
  console.warn('⚠️ YOUTUBE_API_KEY not set. YouTube video search will fail.');
}

/**
 * Search for YouTube videos for a skill
 * @param {string} skillName - Name of the skill
 * @param {string} skillDescription - Description of the skill
 * @returns {Promise<Array>} Array of YouTube video recommendations
 */
async function generateYouTubeRecommendations(skillName, skillDescription) {
  if (!YOUTUBE_API_KEY) {
    console.error('❌ YOUTUBE_API_KEY not set');
    return [];
  }

  try {
    // Search query combining skill name and educational keywords
    const searchQuery = `${skillName} tutorial course learn`;

    const response = await axios.get(`${YOUTUBE_BASE}/search`, {
      params: {
        part: 'snippet',
        q: searchQuery,
        type: 'video',
        maxResults: 10, // Get more results to filter quality videos
        order: 'relevance',
        videoCategoryId: '27', // Education category
        key: YOUTUBE_API_KEY,
        relevanceLanguage: 'en',
        regionCode: 'US'
      }
    });

    if (!response.data.items || response.data.items.length === 0) {
      console.warn('⚠️ No videos found for skill:', skillName);
      return [];
    }

    // Get video IDs for fetching detailed information
    const videoIds = response.data.items.slice(0, 10).map(item => item.id.videoId);

    // Fetch video statistics and details
    const detailsResponse = await axios.get(`${YOUTUBE_BASE}/videos`, {
      params: {
        part: 'snippet,contentDetails,statistics',
        id: videoIds.join(','),
        key: YOUTUBE_API_KEY
      }
    });

    if (!detailsResponse.data.items || detailsResponse.data.items.length === 0) {
      console.warn('⚠️ Could not fetch video details');
      return [];
    }

    // Transform API response into our format and select top 1 most popular
    const videos = detailsResponse.data.items
      .map(video => {
        const snippet = video.snippet;
        const contentDetails = video.contentDetails;
        const statistics = video.statistics;

        // Parse duration (ISO 8601 format: PT1H23M45S)
        const duration = parseDuration(contentDetails.duration);

        // Estimate difficulty based on duration and view count
        const viewCount = parseInt(statistics.viewCount || 0);
        const level = estimateLevel(duration, viewCount);

        return {
          title: snippet.title,
          videoId: video.id,
          channel: snippet.channelTitle,
          description: snippet.description.substring(0, 150) + (snippet.description.length > 150 ? '...' : ''),
          duration: duration,
          level: level,
          thumbnail: snippet.thumbnails.high?.url || snippet.thumbnails.default?.url,
          viewCount: formatViewCount(viewCount),
          rawViewCount: viewCount,
          publishedAt: new Date(snippet.publishedAt).toLocaleDateString()
        };
      })
      .sort((a, b) => {
        // Prioritize videos by raw view count (most popular first)
        return b.rawViewCount - a.rawViewCount;
      })
      .slice(0, 6); // Return top 6 videos (1 featured + 5 for recommendations)

    console.log(`✅ Found ${videos.length} videos for skill: ${skillName}`);
    return videos;
  } catch (error) {
    console.error('❌ Error searching YouTube videos:', error.message);
    if (error.response?.status === 403) {
      console.error('❌ YouTube API quota exceeded or API key invalid');
    }
    return [];
  }
}

/**
 * Parse ISO 8601 duration to readable format
 * @param {string} duration - ISO 8601 duration (e.g., "PT1H23M45S")
 * @returns {string} Formatted duration (e.g., "1:23:45")
 */
function parseDuration(duration) {
  const match = duration.match(/PT(\d+H)?(\d+M)?(\d+S)?/);
  if (!match) return '0:00';

  const hours = (match[1] || '').replace('H', '');
  const minutes = (match[2] || '').replace('M', '');
  const seconds = (match[3] || '').replace('S', '');

  const h = parseInt(hours) || 0;
  const m = parseInt(minutes) || 0;
  const s = parseInt(seconds) || 0;

  if (h > 0) {
    return `${h}:${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
  }
  return `${m}:${String(s).padStart(2, '0')}`;
}

/**
 * Estimate difficulty level based on duration and view count
 * @param {string} duration - Video duration
 * @param {number} viewCount - View count
 * @returns {string} Difficulty level
 */
function estimateLevel(duration, viewCount) {
  return 'Advanced';
}

/**
 * Format view count to readable format
 * @param {number} count - View count
 * @returns {string} Formatted count (e.g., "1.2M", "50K")
 */
function formatViewCount(count) {
  if (count >= 1000000) {
    return (count / 1000000).toFixed(1) + 'M';
  } else if (count >= 1000) {
    return (count / 1000).toFixed(1) + 'K';
  }
  return count.toString();
}

module.exports = {
  generateYouTubeRecommendations
};
