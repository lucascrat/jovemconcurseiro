export class YouTubeService {
  private readonly apiKey: string;
  private readonly baseUrl = 'https://www.googleapis.com/youtube/v3';

  constructor() {
    this.apiKey = process.env.YOUTUBE_API_KEY || '';
  }

  async searchStudyVideo(query: string) {
    if (!this.apiKey) {
      throw new Error('YOUTUBE_API_KEY is not defined in .env');
    }

    const url = new URL(`${this.baseUrl}/search`);
    url.searchParams.append('part', 'snippet');
    // Acrescemos "concurso publico aula" para direcionar o algoritmo para conteúdo de estudo
    url.searchParams.append('q', `${query} concurso publico aula`);
    url.searchParams.append('type', 'video');
    url.searchParams.append('maxResults', '1');
    url.searchParams.append('relevanceLanguage', 'pt');
    url.searchParams.append('key', this.apiKey);

    const response = await fetch(url.toString());
    const data = await response.json() as any;

    if (data.items && data.items.length > 0) {
      const item = data.items[0];
      return {
        videoId: item.id.videoId,
        videoUrl: `https://youtube.com/watch?v=${item.id.videoId}`,
        title: item.snippet.title,
        thumbnailUrl: item.snippet.thumbnails?.high?.url || item.snippet.thumbnails?.default?.url,
        description: item.snippet.description,
      };
    }
    return null;
  }
}
