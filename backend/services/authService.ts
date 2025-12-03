export const authService = {
  login: async (email: string, password: string) => {
    // Placeholder for login logic
    console.log('Logging in', email)
    return { user: { email }, token: 'placeholder-token' }
  },
  logout: async () => {
    // Placeholder for logout logic
    console.log('Logging out')
  }
}
