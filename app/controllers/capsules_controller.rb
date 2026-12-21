class CapsulesController < ApplicationController
  def index
    @capsules = Capsule.all
  end

  def show
    @capsule = Capsule.find(params[:id])
  end

  def new
    @capsule = Capsule.new
  end

  def create
    @capsule = Capsule.new(capsule_params)

    if @capsule.save
      redirect_to @capsule
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def capsule_params
    params.require(:capsule).permit(:title, :body, :unlock_on)
  end
end

