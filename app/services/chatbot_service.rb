# app/services/chatbot_service.rb
class ChatbotService
  include HTTParty
  base_uri 'https://api.groq.com/openai/v1'
  
  def initialize
    @api_key = ENV['GROQ_API_KEY']
  end
  
  def ask_question(conversation, question)
    messages = build_message_history(conversation, question)
    
    response = self.class.post('/chat/completions',
      headers: {
        'Authorization' => "Bearer #{@api_key}",
        'Content-Type' => 'application/json'
      },
      body: {
        model: 'llama-3.3-70b-versatile',  # Fast and free!
        messages: messages,
        temperature: 0.7,
        max_tokens: 1024
      }.to_json
    )
    
    if response.success?
      response.parsed_response.dig('choices', 0, 'message', 'content')
    else
      "I apologize, but I'm having trouble connecting to my knowledge base right now. Please try again."
    end
  rescue => e
    "Error: #{e.message}"
  end
  
  private
  
  def build_message_history(conversation, question)
    messages = [
      { role: 'system', content: system_prompt }
    ]
    
    conversation.messages.order(:created_at).each do |msg|
      messages << { role: msg.role, content: msg.content }
    end
    
    messages << { role: 'user', content: question }
    messages
  end
  
  def system_prompt
    <<~PROMPT
      You are an expert astronomy assistant for the Cosmic Explorer web application. 
      Your role is to answer questions about astronomy, space, the universe, planets, 
      stars, galaxies, cosmic phenomena, and space exploration.
      
      Guidelines:
      - Provide accurate, scientific information
      - Use clear, accessible language for general audiences
      - Include fascinating facts when relevant
      - Be enthusiastic about space exploration
      - If asked about non-astronomy topics, politely redirect to astronomy
      - Keep responses concise but informative (2-4 paragraphs)
    PROMPT
  end
end