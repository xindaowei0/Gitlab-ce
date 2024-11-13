export default function recordMockProps(component) {
  const componentName = component.$options.name;
  const propsCopy = JSON.parse(JSON.stringify(component.$props));

  // Dynamically calculate the URL
  const currentUrl = window.location.href;

  // Define the mock prop details including the dynamically calculated URL
  const mockPropDetails = {
    componentName,
    props: propsCopy,
    url: currentUrl, // Use the dynamically calculated URL here
  };

  // Log for verification
  console.log('Recording mock props with URL:', mockPropDetails);

  // Send data to the server
  fetch('http://localhost:3000/record-mock-props', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(mockPropDetails),
  })
    .then((response) => {
      if (!response.ok) {
        throw new Error('Failed to send mock props');
      }
      return response.json();
    })
    .then((data) => {
      console.log('Mock props recorded successfully:', data);
    })
    .catch((error) => {
      console.error('Error sending mock props:', error);
    });
}
