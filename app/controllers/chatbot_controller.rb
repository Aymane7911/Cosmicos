# app/controllers/chatbot_controller.rb
class ChatbotController < ApplicationController
  def index
    @conversation = Conversation.find_or_create_by(session_id: session.id.to_s)
    @messages = @conversation.messages.order(:created_at)
  end
  
  def ask
    @conversation = Conversation.find_or_create_by(session_id: session.id.to_s)
    
    # Handle JSON request body
    if request.content_type == 'application/json'
      question = JSON.parse(request.body.read)['question']
    else
      question = params[:question]
    end
    
    # Save user message
    user_message = @conversation.messages.create!(role: 'user', content: question)
    
    # Get AI response
    chatbot = ChatbotService.new
    response = chatbot.ask_question(@conversation, question)
    
    # Save assistant message
    assistant_message = @conversation.messages.create!(role: 'assistant', content: response)
    
    respond_to do |format|
      format.json { render json: { response: response } }
      format.turbo_stream
      format.html { redirect_to chatbot_path }
    end
  end
end