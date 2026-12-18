class Ability
  include CanCan::Ability

  def initialize(user)
    can :read, Game
    can [:use, :create_user], Invite

    return unless user.present?

    can :manage, Collection, user_id: user.id

    return unless user.admin?

    can :access, :admin
    can :manage, Post
    can :read, Subscription
    can :read, AccessRequest
    can :create, Invite
  end
end