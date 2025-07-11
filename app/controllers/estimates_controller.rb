class EstimatesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_project
  before_action :set_estimate

  def show
    @estimate = @project.estimates.first_or_initialize
  end

  def pdf
    @estimate = @project.estimates.first
    
    respond_to do |format|
      format.pdf do
        html_content = render_to_string(
          template: 'estimates/pdf',
          layout: 'pdf'
        )
        
        pdf = Grover.new(html_content, {
          format: 'A4',
          margin: {
            top: '1cm',
            bottom: '1cm',
            left: '1cm',
            right: '1cm'
          },
          print_background: true,
          display_header_footer: false
        }).to_pdf
        
        send_data pdf, 
          filename: "estimate_#{@project.id}.pdf",
          type: 'application/pdf',
          disposition: 'attachment'
      end
    end
  end

  private

  def set_project
    @project = current_user.projects.find(params[:id])
  end

  def set_estimate
    @estimate = @project.estimates.first
  end
end
