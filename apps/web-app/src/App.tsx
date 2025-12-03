import { BrowserRouter } from 'react-router-dom'
import AppRoutes from './routes'
import { AuthProvider } from './context/AuthContext'
import { InstanceProvider } from './context/InstanceContext'

function App() {
  return (
    <BrowserRouter>
      <InstanceProvider>
        <AuthProvider>
          <AppRoutes />
        </AuthProvider>
      </InstanceProvider>
    </BrowserRouter>
  )
}

export default App
