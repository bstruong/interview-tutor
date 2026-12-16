module ApplicationHelper
  def voice_coach_transcript(text)
    Voice::TranscriptMarkup.call(text)
  end
end
