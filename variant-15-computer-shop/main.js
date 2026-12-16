const input_ids = ["name", "device", "count", "date", "email"];

const form = document.getElementById("form");
const tableBody = document.getElementById("table-body");

form.addEventListener("submit", function (event) {
  event.preventDefault();

  const row = document.createElement("tr");

  for (let i = 0; i < input_ids.length; i++) {
    const field = document.getElementById(input_ids[i]);
    const cell = document.createElement("td");
    cell.textContent = field.value;
    row.appendChild(cell);
  }

  tableBody.appendChild(row);
  form.reset();
});
